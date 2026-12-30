package geodata

import (
	"bufio"
	"errors"
	"fmt"
	"os"
	"strings"

	"github.com/metacubex/mihomo/common/singleflight"
	"github.com/metacubex/mihomo/component/geodata/router"
	C "github.com/metacubex/mihomo/constant"
	"github.com/metacubex/mihomo/log"
)

var (
	geoMode        bool
	geoLoaderName  = "memconservative"
	geoSiteMatcher = "succinct"
)

//  geoLoaderName = "standard"

func GeodataMode() bool {
	return geoMode
}

func LoaderName() string {
	return geoLoaderName
}

func SiteMatcherName() string {
	return geoSiteMatcher
}

func SetGeodataMode(newGeodataMode bool) {
	geoMode = newGeodataMode
}

func SetLoader(newLoader string) {
	if newLoader == "memc" {
		newLoader = "memconservative"
	}
	geoLoaderName = newLoader
}

func SetSiteMatcher(newMatcher string) {
	switch newMatcher {
	case "mph", "hybrid":
		geoSiteMatcher = "mph"
	default:
		geoSiteMatcher = "succinct"
	}
}

// ErrGeoEntryNotFound marks a structurally valid geodata file
// that simply has no entry for the requested list/country.
// Loaders wrap it so callers can tell "good file, missing CN"
// apart from corruption: the former must never trigger the
// download-replacement self-heal, which would delete a good
// file as "still invalid" and replay the invalid -> download
// -> still-invalid loop (combined53).
var ErrGeoEntryNotFound = errors.New("geo entry not found")

func Verify(name string) error {
	// Dispatch on the literal file name, never a mutable global:
	// a metadb name reaching here must not be decoded as GeoIP.dat.
	switch {
	case strings.EqualFold(name, C.GeositeName):
		if err := verifyGeoDataStream(C.Path.GeoSite(), true); err != nil {
			return err
		}
		_, err := LoadGeoSiteMatcher("CN")
		return err
	case strings.EqualFold(name, C.GeoipName):
		if err := verifyGeoDataStream(C.Path.GeoIP(), false); err != nil {
			return err
		}
		_, err := LoadGeoIPMatcher("CN")
		return err
	default:
		return fmt.Errorf("not support name")
	}
}

// verifyGeoDataStream validates the protobuf stream of a geodata file
// (T612 vendored patch, registered in core/VENDORED_PATCHES.md). The
// CN-only matcher load in Verify cannot notice a file truncated after the
// CN section — the CN list sits at the head of the file — while a complete
// stream walk fails whenever a truncation cuts an entry short or the
// stream is otherwise corrupt (upstream MetaCubeX/mihomo#3543).
//
// Memory-opt: the walk is streaming and schema-aware. It checks every
// tag, wire type and length-delimited boundary down to the leaf
// messages (Domain/Attribute/CIDR) and skips payload bytes without
// materializing them, so the transient peak is one 32KiB buffer
// instead of the whole file plus a full object graph (tens of MB at
// every process start). Truncation/corruption detection is the same
// as the previous full decode for structural damage; the one check
// dropped is UTF-8 validity inside string payloads, which the loader
// still enforces when a list is actually decoded.
func verifyGeoDataStream(path string, site bool) error {
	kind := "geoip"
	schema := geoIPListSchema
	if site {
		kind = "geosite"
		schema = geoSiteListSchema
	}
	f, err := os.Open(path)
	if err != nil {
		return err
	}
	defer f.Close()
	info, err := f.Stat()
	if err != nil {
		return err
	}
	scanner := &geoWireScanner{r: bufio.NewReaderSize(f, 32*1024)}
	entries, err := scanner.validateMessage(info.Size(), schema, 0)
	if err != nil {
		return fmt.Errorf("%s stream invalid: %w", kind, err)
	}
	if entries == 0 {
		return fmt.Errorf("%s stream invalid: no entries", kind)
	}
	return nil
}

// geoFieldSpec is the expected wire type of one known field and, for
// embedded messages, the nested schema. Unknown fields are skipped by
// wire type alone, exactly as a full decode stores them raw.
type geoFieldSpec struct {
	wire uint64
	sub  *geoMsgSchema
}

type geoMsgSchema map[uint64]geoFieldSpec

// Schemas mirror component/geodata/router/config.proto.
var (
	geoDomainAttributeSchema = &geoMsgSchema{1: {wire: 2}, 2: {wire: 0}, 3: {wire: 0}}
	geoDomainSchema          = &geoMsgSchema{1: {wire: 0}, 2: {wire: 2}, 3: {wire: 2, sub: geoDomainAttributeSchema}}
	geoSiteSchema            = &geoMsgSchema{1: {wire: 2}, 2: {wire: 2, sub: geoDomainSchema}}
	geoSiteListSchema        = &geoMsgSchema{1: {wire: 2, sub: geoSiteSchema}}

	geoCIDRSchema   = &geoMsgSchema{1: {wire: 2}, 2: {wire: 0}}
	geoIPSchema     = &geoMsgSchema{1: {wire: 2}, 2: {wire: 2, sub: geoCIDRSchema}, 3: {wire: 0}}
	geoIPListSchema = &geoMsgSchema{1: {wire: 2, sub: geoIPSchema}}
)

type geoWireScanner struct {
	r *bufio.Reader
}

// validateMessage walks one message of exactly size bytes and returns
// the number of top-level entry fields (field 1, length-delimited)
// seen; nested calls ignore the count.
func (s *geoWireScanner) validateMessage(size int64, schema *geoMsgSchema, depth int) (int, error) {
	if depth > 10000 {
		return 0, fmt.Errorf("message nesting too deep")
	}
	entries := 0
	rem := size
	for rem > 0 {
		tag, err := s.varint(&rem)
		if err != nil {
			return 0, err
		}
		field, wire := tag>>3, tag&7
		if field == 0 {
			return 0, fmt.Errorf("invalid field number 0")
		}
		if wire == 4 {
			return 0, fmt.Errorf("unexpected end-group tag for field %d", field)
		}
		var sub *geoMsgSchema
		if spec, known := (*schema)[field]; known {
			if wire != spec.wire {
				return 0, fmt.Errorf("field %d has wire type %d, want %d", field, wire, spec.wire)
			}
			sub = spec.sub
			if depth == 0 && field == 1 {
				entries++
			}
		}
		if err := s.fieldBody(field, wire, &rem, sub, depth); err != nil {
			return 0, err
		}
	}
	return entries, nil
}

// fieldBody consumes one field body of the given wire type, recursing
// into embedded messages (sub != nil) and groups.
func (s *geoWireScanner) fieldBody(field, wire uint64, rem *int64, sub *geoMsgSchema, depth int) error {
	switch wire {
	case 0: // varint
		_, err := s.varint(rem)
		return err
	case 1: // 64-bit
		return s.skip(rem, 8)
	case 5: // 32-bit
		return s.skip(rem, 4)
	case 2: // length-delimited
		length, err := s.varint(rem)
		if err != nil {
			return err
		}
		if length > uint64(*rem) {
			return fmt.Errorf("field %d length %d exceeds remaining %d bytes (truncated)", field, length, *rem)
		}
		if sub != nil {
			if _, err := s.validateMessage(int64(length), sub, depth+1); err != nil {
				return err
			}
			*rem -= int64(length)
			return nil
		}
		return s.skip(rem, int64(length))
	case 3: // group: fields until the matching end-group tag
		if depth > 10000 {
			return fmt.Errorf("message nesting too deep")
		}
		for {
			if *rem <= 0 {
				return fmt.Errorf("unterminated group field %d", field)
			}
			tag, err := s.varint(rem)
			if err != nil {
				return err
			}
			f, w := tag>>3, tag&7
			if f == 0 {
				return fmt.Errorf("invalid field number 0")
			}
			if w == 4 {
				if f != field {
					return fmt.Errorf("end-group tag for field %d inside group field %d", f, field)
				}
				return nil
			}
			if err := s.fieldBody(f, w, rem, nil, depth+1); err != nil {
				return err
			}
		}
	default:
		return fmt.Errorf("invalid wire type %d for field %d", wire, field)
	}
}

func (s *geoWireScanner) varint(rem *int64) (uint64, error) {
	var v uint64
	for i := 0; i < 10; i++ {
		if *rem <= 0 {
			return 0, fmt.Errorf("truncated varint")
		}
		b, err := s.r.ReadByte()
		if err != nil {
			return 0, fmt.Errorf("truncated varint: %w", err)
		}
		*rem--
		if i == 9 && b > 1 {
			return 0, fmt.Errorf("varint overflow")
		}
		v |= uint64(b&0x7f) << (7 * i)
		if b < 0x80 {
			return v, nil
		}
	}
	return 0, fmt.Errorf("varint overflow")
}

func (s *geoWireScanner) skip(rem *int64, n int64) error {
	if n > *rem {
		return fmt.Errorf("truncated field body: need %d bytes, %d remain", n, *rem)
	}
	for n > 0 {
		chunk := n
		if chunk > 1<<30 {
			chunk = 1 << 30
		}
		discarded, err := s.r.Discard(int(chunk))
		n -= int64(discarded)
		*rem -= int64(discarded)
		if err != nil {
			return fmt.Errorf("truncated field body: %w", err)
		}
	}
	return nil
}

// The raw domain list is deliberately NOT retained (no StoreResult):
// a large list (CN ≈ 240k domains) costs ~14-16MB of heap objects, and
// once a matcher is built nothing needs the raw list again — the
// succinct/mph matchers copy what they need. Concurrent builds of
// variants of the same list still share one in-flight decode; a later
// @attr variant or a rebuild after ClearGeoSiteCache re-decodes the
// list from disk on demand. Only the built matchers stay cached.
// Registered in core/VENDORED_PATCHES.md (memory-opt).
var loadGeoSiteMatcherListSF = singleflight.Group[[]*router.Domain]{}
var loadGeoSiteMatcherSF = singleflight.Group[router.DomainMatcher]{StoreResult: true}

func LoadGeoSiteMatcher(countryCode string) (router.DomainMatcher, error) {
	if countryCode == "" {
		return nil, fmt.Errorf("country code could not be empty")
	}

	not := false
	if countryCode[0] == '!' {
		not = true
		countryCode = countryCode[1:]
		if countryCode == "" {
			return nil, fmt.Errorf("country code could not be empty")
		}
	}
	countryCode = strings.ToLower(countryCode)

	parts := strings.Split(countryCode, "@")
	listName := strings.TrimSpace(parts[0])
	attrVal := parts[1:]
	attrs := parseAttrs(attrVal)

	if listName == "" {
		return nil, fmt.Errorf("empty listname in rule: %s", countryCode)
	}

	matcherName := listName
	if !attrs.IsEmpty() {
		matcherName += "@" + attrs.String()
	}
	matcher, err, shared := loadGeoSiteMatcherSF.Do(matcherName, func() (router.DomainMatcher, error) {
		log.Infoln("Load GeoSite rule: %s", matcherName)
		domains, err, _ := loadGeoSiteMatcherListSF.Do(listName, func() ([]*router.Domain, error) {
			geoLoader, err := GetGeoDataLoader(geoLoaderName)
			if err != nil {
				return nil, err
			}
			return geoLoader.LoadGeoSite(listName)
		})
		if err != nil {
			return nil, err
		}

		if attrs.IsEmpty() {
			if strings.Contains(countryCode, "@") {
				log.Warnln("empty attribute list: %s", countryCode)
			}
		} else {
			filteredDomains := make([]*router.Domain, 0, len(domains))
			hasAttrMatched := false
			for _, domain := range domains {
				if attrs.Match(domain) {
					hasAttrMatched = true
					filteredDomains = append(filteredDomains, domain)
				}
			}
			if !hasAttrMatched {
				log.Warnln("attribute match no rule: geosite: %s", countryCode)
			}
			domains = filteredDomains
		}

		/**
		linear: linear algorithm
		matcher, err := router.NewDomainMatcher(domains)
		mph：minimal perfect hash algorithm
		*/
		if geoSiteMatcher == "mph" {
			return router.NewMphMatcherGroup(domains)
		} else {
			return router.NewSuccinctMatcherGroup(domains)
		}
	})
	if err != nil {
		if !shared {
			loadGeoSiteMatcherSF.Forget(matcherName) // don't store the error result
		}
		return nil, err
	}
	if not {
		matcher = router.NewNotDomainMatcherGroup(matcher)
	}

	return matcher, nil
}

var loadGeoIPMatcherSF = singleflight.Group[router.IPMatcher]{StoreResult: true}

func LoadGeoIPMatcher(country string) (router.IPMatcher, error) {
	if len(country) == 0 {
		return nil, fmt.Errorf("country code could not be empty")
	}

	not := false
	if country[0] == '!' {
		not = true
		country = country[1:]
	}
	country = strings.ToLower(country)

	matcher, err, shared := loadGeoIPMatcherSF.Do(country, func() (router.IPMatcher, error) {
		log.Infoln("Load GeoIP rule: %s", country)
		geoLoader, err := GetGeoDataLoader(geoLoaderName)
		if err != nil {
			return nil, err
		}
		cidrList, err := geoLoader.LoadGeoIP(country)
		if err != nil {
			return nil, err
		}
		return router.NewGeoIPMatcher(cidrList)
	})
	if err != nil {
		if !shared {
			loadGeoIPMatcherSF.Forget(country) // don't store the error result
			log.Warnln("Load GeoIP rule: %s", country)
		}
		return nil, err
	}
	if not {
		matcher = router.NewNotIpMatcherGroup(matcher)
	}
	return matcher, nil
}

func ClearGeoSiteCache() {
	loadGeoSiteMatcherListSF.Reset()
	loadGeoSiteMatcherSF.Reset()
}

func ClearGeoIPCache() {
	loadGeoIPMatcherSF.Reset()
}
