package provider

import (
	"fmt"
	"math"

	C "github.com/metacubex/mihomo/constant"
	P "github.com/metacubex/mihomo/constant/provider"
	"github.com/metacubex/mihomo/log"
	"github.com/metacubex/mihomo/rules/common"
)

type classicalStrategy struct {
	rules []C.Rule
	// The accepted payload lines are retained verbatim so a
	// snapshot consumer (Rust rule-match engine) can rebuild the
	// exact same classical set; reconstructing from parsed rules
	// would lose params such as no-resolve/src. They are stored
	// as one concatenated blob plus uint32 offsets instead of a
	// []string: a large classical set otherwise pays a 16-byte
	// string header (plus a separate allocation header) per line
	// on top of the parsed rules, which is pure resident overhead
	// under the core memory target. DumpPayload materialises the
	// []string view only when a snapshot actually asks for it.
	// The blob is a []byte so building it is amortised append,
	// not repeated string concatenation.
	payloadBlob     []byte
	payloadOffsets  []uint32
	payloadOverflow bool
	count           int
	parse           common.ParseRuleFunc
}

func (c *classicalStrategy) Behavior() P.RuleBehavior {
	return P.Classical
}

func (c *classicalStrategy) Match(metadata *C.Metadata, helper C.RuleMatchHelper) bool {
	for _, rule := range c.rules {
		if m, _ := rule.Match(metadata, helper); m {
			return true
		}
	}

	return false
}

func (c *classicalStrategy) Count() int {
	return c.count
}

func (c *classicalStrategy) Reset() {
	c.rules = nil
	c.payloadBlob = nil
	c.payloadOffsets = nil
	c.payloadOverflow = false
	c.count = 0
}

// PayloadOverflow reports whether the retained payload exceeded
// the uint32 offset capacity and was dropped. DumpPayload also
// returns nil for an empty set, so consumers that must not
// mistake an overflowed set for an empty one check this first
// and fall back conservatively (whole-set Go matching / keep
// geo data resident).
func (c *classicalStrategy) PayloadOverflow() bool {
	return c.payloadOverflow
}

// DumpPayload emits the accepted classical payload lines verbatim.
// It returns nil when the payload exceeded the uint32 offset
// capacity: a partial snapshot would silently change rule
// semantics, so snapshot consumers must treat the set as
// non-exportable and fall back to the Go matcher instead.
func (c *classicalStrategy) DumpPayload() []string {
	if c.payloadOverflow || len(c.payloadOffsets) == 0 {
		return nil
	}
	lines := make([]string, len(c.payloadOffsets))
	for i, off := range c.payloadOffsets {
		end := len(c.payloadBlob)
		if i+1 < len(c.payloadOffsets) {
			end = int(c.payloadOffsets[i+1])
		}
		lines[i] = string(c.payloadBlob[int(off):end])
	}
	return lines
}

func (c *classicalStrategy) Insert(rule string) {
	r, err := c.payloadToRule(rule)
	if err != nil {
		log.Warnln("parse classical rule [%s] error: %s", rule, err.Error())
		return
	}
	c.rules = append(c.rules, r)
	c.appendPayload(rule)
	c.count++
}

func (c *classicalStrategy) appendPayload(rule string) {
	c.appendPayloadWithLimit(rule, math.MaxUint32)
}

func (c *classicalStrategy) appendPayloadWithLimit(rule string, limit uint64) {
	if c.payloadOverflow {
		return
	}
	if uint64(len(c.payloadBlob))+uint64(len(rule)) > limit {
		// Never wrap an offset: drop the retained payload and
		// mark the set non-exportable. Matching is unaffected
		// because the parsed rules are retained separately.
		c.payloadOverflow = true
		c.payloadBlob = nil
		c.payloadOffsets = nil
		log.Warnln("classical payload snapshot disabled: payload exceeds offset capacity")
		return
	}
	c.payloadOffsets = append(c.payloadOffsets, uint32(len(c.payloadBlob)))
	c.payloadBlob = append(c.payloadBlob, rule...)
}

func (c *classicalStrategy) payloadToRule(rule string) (C.Rule, error) {
	tp, payload, target, params := common.ParseRulePayload(rule, false)
	switch tp {
	case "MATCH", "RULE-SET", "SUB-RULE":
		return nil, fmt.Errorf("unsupported rule type on classical rule-set: %s", tp)
	}
	return c.parse(tp, payload, target, params, nil)
}

// FinishInsert trims append growth slack so the resident blob
// and offset table are exactly sized for the life of the set.
func (c *classicalStrategy) FinishInsert() {
	if cap(c.payloadBlob) > len(c.payloadBlob) {
		blob := make([]byte, len(c.payloadBlob))
		copy(blob, c.payloadBlob)
		c.payloadBlob = blob
	}
	if cap(c.payloadOffsets) > len(c.payloadOffsets) {
		offsets := make([]uint32, len(c.payloadOffsets))
		copy(offsets, c.payloadOffsets)
		c.payloadOffsets = offsets
	}
}

func NewClassicalStrategy(parse common.ParseRuleFunc) *classicalStrategy {
	return &classicalStrategy{rules: []C.Rule{}, parse: parse}
}
