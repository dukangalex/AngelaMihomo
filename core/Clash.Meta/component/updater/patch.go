package updater

import (
	"bytes"
	"fmt"
	"os"

	"github.com/metacubex/mihomo/component/geodata"
	"github.com/metacubex/mihomo/component/mmdb"
	"github.com/oschwald/maxminddb-golang"
)

// geoFileUnchanged reports whether the file at path already
// holds exactly data. T647 M1: a manual geo sync whose download
// is byte-identical must not rewrite the file — the rewrite
// moved mtime and the UI reported "updated" for a check that
// changed nothing, the same stamp-without-event the provider
// path fixed in T644.
func geoFileUnchanged(path string, data []byte) bool {
	current, err := os.ReadFile(path)
	return err == nil && bytes.Equal(current, data)
}

// UpdateMMDBWithPath downloads and validates the MMDB, then
// swaps it in only when the bytes differ. The bool reports
// whether the file actually changed (T647 M1).
func UpdateMMDBWithPath(path string) (bool, error) {
	defer mmdb.ReloadIP()
	data, err := downloadGeoForBytes(geodata.MmdbUrl())
	if err != nil {
		return false, fmt.Errorf("can't download MMDB database file: %w", err)
	}
	instance, err := maxminddb.FromBytes(data)
	if err != nil {
		return false, fmt.Errorf("invalid MMDB database file: %s", err)
	}
	_ = instance.Close()
	if geoFileUnchanged(path, data) {
		return false, nil
	}

	mmdb.IPInstance().Reader.Close()
	if err = saveFile(data, path); err != nil {
		return false, fmt.Errorf("can't save MMDB database file: %w", err)
	}
	return true, nil
}

func UpdateASNWithPath(path string) (bool, error) {
	defer mmdb.ReloadASN()
	data, err := downloadGeoForBytes(geodata.ASNUrl())
	if err != nil {
		return false, fmt.Errorf("can't download ASN database file: %w", err)
	}

	instance, err := maxminddb.FromBytes(data)
	if err != nil {
		return false, fmt.Errorf("invalid ASN database file: %s", err)
	}
	_ = instance.Close()
	if geoFileUnchanged(path, data) {
		return false, nil
	}

	mmdb.ASNInstance().Reader.Close()
	if err = saveFile(data, path); err != nil {
		return false, fmt.Errorf("can't save ASN database file: %w", err)
	}
	return true, nil
}

func UpdateGeoIpWithPath(path string) (bool, error) {
	geoLoader, err := geodata.GetGeoDataLoader("standard")
	data, err := downloadGeoForBytes(geodata.GeoIpUrl())
	if err != nil {
		return false, fmt.Errorf("can't download GeoIP database file: %w", err)
	}
	if _, err = geoLoader.LoadIPByBytes(data, "cn"); err != nil {
		return false, fmt.Errorf("invalid GeoIP database file: %s", err)
	}
	if geoFileUnchanged(path, data) {
		return false, nil
	}
	if err = saveFile(data, path); err != nil {
		return false, fmt.Errorf("can't save GeoIP database file: %w", err)
	}
	return true, nil
}

func UpdateGeoSiteWithPath(path string) (bool, error) {
	geoLoader, err := geodata.GetGeoDataLoader("standard")
	data, err := downloadGeoForBytes(geodata.GeoSiteUrl())
	if err != nil {
		return false, fmt.Errorf("can't download GeoSite database file: %w", err)
	}

	if _, err = geoLoader.LoadSiteByBytes(data, "cn"); err != nil {
		return false, fmt.Errorf("invalid GeoSite database file: %s", err)
	}
	if geoFileUnchanged(path, data) {
		return false, nil
	}

	if err = saveFile(data, path); err != nil {
		return false, fmt.Errorf("can't save GeoSite database file: %w", err)
	}
	return true, nil
}
