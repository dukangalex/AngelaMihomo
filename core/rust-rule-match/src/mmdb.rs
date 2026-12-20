//! Minimal MaxMind DB (.mmdb) reader for ASN lookups (IP-ASN /
//! SRC-IP-ASN) and country-code lookups (GEOIP).
//!
//! Only what the rule engine needs: metadata (record size, node count,
//! ip version), binary search tree traversal, and decoding the fields
//! of the data record. Both databases are file-backed via pread: the
//! search tree and data section stay on disk (Go mmaps them;
//! duplicating ~8-12MB of ASN.mmdb into Rust heap would eat the
//! rule-structure memory win). A small bounded lookup cache absorbs
//! repeated destination IPs on the hot path.
//!
//! ASN semantics mirror mihomo: it opens `ASN.mmdb` (GeoLite2-ASN
//! layout) and compares the decimal string of
//! `autonomous_system_number` against the rule payload. A
//! missing/unreadable database is a load error so the host can fall
//! back to the Go implementation instead of silently never matching.

use std::collections::HashMap;
use std::fs::File;
use std::path::Path;
use std::sync::Mutex;

use crate::{Ip, LoadError, Res};

const METADATA_MARKER: &[u8] = b"\xab\xcd\xefMaxMind.com";

/// Shared file-backed MMDB handle: metadata parsed from the file tail,
/// tree nodes and data records fetched on demand with pread.
struct MmdbFile {
    file: File,
    len: usize,
    node_count: u32,
    record_size: u32, // bits per record: 24, 28 or 32
    ip_version: u32,  // 4 or 6
    search_tree_size: usize,
    db_type: String,
    label: &'static str,
}

impl MmdbFile {
    fn load(path: &Path, label: &'static str, open_context: String) -> Res<MmdbFile> {
        let file =
            File::open(path).map_err(|e| LoadError::invalid(format!("{open_context}: {e}")))?;
        let len = file
            .metadata()
            .map_err(|e| LoadError::invalid(format!("{label}: {e}")))?
            .len() as usize;
        // Metadata sits in the last 128 KiB.
        let tail_len = len.min(128 * 1024);
        let mut tail = vec![0u8; tail_len];
        read_exact_at(&file, &mut tail, (len - tail_len) as u64)
            .map_err(|e| LoadError::invalid(format!("{label}: {e}")))?;
        let meta_rel = find_metadata(&tail)
            .ok_or_else(|| LoadError::invalid(format!("{label}: metadata marker not found")))?;
        let (meta, _) = decode(&tail, meta_rel, 0)?;
        let get_u32 = |key: &str| -> Res<u32> {
            match map_get(&meta, key) {
                Some(Value::UInt(v)) => Ok(*v as u32),
                _ => Err(LoadError::invalid(format!(
                    "{label}: metadata missing {key}"
                ))),
            }
        };
        let node_count = get_u32("node_count")?;
        let record_size = get_u32("record_size")?;
        let ip_version = get_u32("ip_version")?;
        if !matches!(record_size, 24 | 28 | 32) {
            return Err(LoadError::invalid(format!(
                "{label}: unsupported record_size {record_size}"
            )));
        }
        let db_type = match map_get(&meta, "database_type") {
            Some(Value::Str(s)) => s.clone(),
            _ => String::new(),
        };
        let search_tree_size = node_count as usize * (record_size as usize / 4);
        if search_tree_size + 16 > len {
            return Err(LoadError::invalid(format!(
                "{label}: truncated search tree"
            )));
        }
        Ok(MmdbFile {
            file,
            len,
            node_count,
            record_size,
            ip_version,
            search_tree_size,
            db_type,
            label,
        })
    }

    fn read_range(&self, off: usize, n: usize) -> Option<Vec<u8>> {
        if off + n > self.len {
            return None;
        }
        let mut buf = vec![0u8; n];
        read_exact_at(&self.file, &mut buf, off as u64).ok()?;
        Some(buf)
    }

    fn read_node(&self, node: u32, right: bool) -> Option<u32> {
        let node_byte_size = (self.record_size as usize) / 4;
        let base = node as usize * node_byte_size;
        let d = self.read_range(base, node_byte_size)?;
        Some(match self.record_size {
            24 => {
                let off = if right { 3 } else { 0 };
                ((d[off] as u32) << 16) | ((d[off + 1] as u32) << 8) | d[off + 2] as u32
            }
            28 => {
                let mid = d[3] as u32;
                if right {
                    ((mid & 0x0f) << 24)
                        | ((d[4] as u32) << 16)
                        | ((d[5] as u32) << 8)
                        | d[6] as u32
                } else {
                    ((mid & 0xf0) << 20)
                        | ((d[0] as u32) << 16)
                        | ((d[1] as u32) << 8)
                        | d[2] as u32
                }
            }
            _ => {
                let off = if right { 4 } else { 0 };
                ((d[off] as u32) << 24)
                    | ((d[off + 1] as u32) << 16)
                    | ((d[off + 2] as u32) << 8)
                    | d[off + 3] as u32
            }
        })
    }

    /// Data-section record for `ip`, or None when the database has no
    /// record for it.
    fn lookup_value(&self, ip: Ip) -> Option<Value> {
        // Build the 128-bit key the way maxminddb-go does.
        // maxminddb-go: IPv4 in an IPv6 tree starts at the node
        // reached by 96 zero bits (::/96), not ::ffff:/96.
        let (key, bits): (u128, u32) = match (self.ip_version, ip.fam) {
            (6, 4) => (ip.v, 128),
            (6, 6) => (ip.v, 128),
            (4, 4) => ((ip.v as u32 as u128) << 96, 32),
            (4, 6) => {
                // IPv6 query in an IPv4 tree: only 4in6 can resolve.
                if ip.v >> 32 == 0xffff {
                    (((ip.v as u32) as u128) << 96, 32)
                } else {
                    return None;
                }
            }
            _ => return None,
        };
        let mut node: u32 = 0;
        for i in 0..bits {
            if node >= self.node_count {
                break;
            }
            let bit = ((key >> (127 - i)) & 1) == 1;
            node = self.read_node(node, bit)?;
        }
        if node <= self.node_count {
            return None; // empty record (== node_count) or internal node
        }
        // Stored record = node_count + 16 (separator) + data-section offset;
        // absolute offset = tree size + separator + data offset.
        let data_off = self.search_tree_size + (node - self.node_count) as usize;
        if data_off >= self.len {
            return None;
        }
        self.decode_at(data_off, self.search_tree_size + 16, 0)
            .ok()
            .map(|(v, _)| v)
    }

    /// File-backed twin of decode_depth: same wire format, bytes
    /// fetched on demand so the data section stays on disk.
    fn decode_at(&self, off: usize, pointer_base: usize, depth: u32) -> Res<(Value, usize)> {
        let label = self.label;
        if depth > 64 || off >= self.len {
            return Err(LoadError::invalid(format!("{label}: corrupt data section")));
        }
        let head = self
            .read_range(off, 16.min(self.len - off))
            .ok_or_else(|| LoadError::invalid(format!("{label}: truncated value")))?;
        let ctrl = head[0];
        let mut pos = off + 1;
        let mut ty = ctrl >> 5;
        let mut size = (ctrl & 0x1f) as usize;
        if ty == 0 {
            if head.len() < 2 {
                return Err(LoadError::invalid(format!(
                    "{label}: truncated extended type"
                )));
            }
            ty = head[1] + 7;
            pos += 1;
        }
        if ty == 1 {
            let psize = ((size >> 3) & 0x3) as usize;
            let mut ptr = (size & 0x7) << (8 * (psize + 1));
            for i in 0..=psize {
                let b = *head
                    .get(pos - off + i)
                    .ok_or_else(|| LoadError::invalid(format!("{label}: truncated pointer")))?;
                ptr |= (b as usize) << (8 * (psize - i));
            }
            if psize == 2 {
                ptr += 526336;
            } else if psize == 1 {
                ptr += 2048;
            }
            let consumed = pos + psize + 1 - off;
            let (value, _) = self.decode_at(pointer_base + ptr, pointer_base, depth + 1)?;
            return Ok((value, consumed));
        }
        match size {
            29 => {
                size = 29 + self.read_be_at(pos, 1)? as usize;
                pos += 1;
            }
            30 => {
                size = 285 + self.read_be_at(pos, 2)? as usize;
                pos += 2;
            }
            31 => {
                size = 65821 + self.read_be_at(pos, 3)? as usize;
                pos += 3;
            }
            _ => {}
        }
        match ty {
            2 => {
                let bytes = self
                    .read_range(pos, size)
                    .ok_or_else(|| LoadError::invalid(format!("{label}: truncated string")))?;
                Ok((
                    Value::Str(String::from_utf8_lossy(&bytes).into_owned()),
                    pos + size - off,
                ))
            }
            5 | 6 | 9 => {
                let v = self.read_be_at(pos, size)?;
                Ok((Value::UInt(v), pos + size - off))
            }
            10 => {
                let v = self.read_be_at(pos, size.min(16))?;
                Ok((Value::UInt(v), pos + size - off))
            }
            7 => {
                let mut entries = Vec::with_capacity(size.min(1024));
                let mut cur = pos;
                for _ in 0..size {
                    let (k, used) = self.decode_at(cur, pointer_base, depth + 1)?;
                    cur += used;
                    let (v, used) = self.decode_at(cur, pointer_base, depth + 1)?;
                    cur += used;
                    if let Value::Str(key) = k {
                        entries.push((key, v));
                    }
                }
                Ok((Value::Map(entries), cur - off))
            }
            11 => {
                let mut items = Vec::with_capacity(size.min(1024));
                let mut cur = pos;
                for _ in 0..size {
                    let (v, used) = self.decode_at(cur, pointer_base, depth + 1)?;
                    cur += used;
                    items.push(v);
                }
                Ok((Value::Array(items), cur - off))
            }
            14 => Ok((Value::Other, pos - off)),
            _ => {
                if pos + size > self.len {
                    return Err(LoadError::invalid(format!("{label}: truncated value")));
                }
                Ok((Value::Other, pos + size - off))
            }
        }
    }

    fn read_be_at(&self, pos: usize, n: usize) -> Res<u128> {
        let label = self.label;
        if n > 16 {
            return Err(LoadError::invalid(format!("{label}: truncated number")));
        }
        let bytes = self
            .read_range(pos, n)
            .ok_or_else(|| LoadError::invalid(format!("{label}: truncated number")))?;
        let mut v: u128 = 0;
        for b in bytes {
            v = (v << 8) | b as u128;
        }
        Ok(v)
    }
}

pub struct AsnDb {
    inner: MmdbFile,
    cache: Mutex<HashMap<(u8, u128), Option<String>>>,
}

impl AsnDb {
    pub fn load(data_dir: &Path) -> Res<AsnDb> {
        let path = data_dir.join("ASN.mmdb");
        let inner = MmdbFile::load(
            &path,
            "ASN.mmdb",
            format!(
                "IP-ASN rule needs ASN.mmdb in data dir ({})",
                path.display()
            ),
        )?;
        Ok(AsnDb {
            inner,
            cache: Mutex::new(HashMap::new()),
        })
    }

    /// Decimal ASN string for `ip`, or None when the database has no
    /// record (mihomo then treats the rule as not matching).
    pub fn lookup_asn(&self, ip: Ip) -> Option<String> {
        if let Ok(cache) = self.cache.lock() {
            if let Some(asn) = cache.get(&(ip.fam, ip.v)) {
                return asn.clone();
            }
        }
        let asn = self.lookup_asn_uncached(ip);
        if let Ok(mut cache) = self.cache.lock() {
            if cache.len() >= 4096 {
                cache.clear();
            }
            cache.insert((ip.fam, ip.v), asn.clone());
        }
        asn
    }

    fn lookup_asn_uncached(&self, ip: Ip) -> Option<String> {
        let value = self.inner.lookup_value(ip)?;
        match map_get(&value, "autonomous_system_number") {
            Some(Value::UInt(v)) => Some(v.to_string()),
            _ => None,
        }
    }
}

fn find_metadata(data: &[u8]) -> Option<usize> {
    // Metadata sits at the end; search the last 128 KiB like maxminddb.
    let start = data.len().saturating_sub(128 * 1024);
    let hay = &data[start..];
    let pos = hay
        .windows(METADATA_MARKER.len())
        .rposition(|w| w == METADATA_MARKER)?;
    Some(start + pos + METADATA_MARKER.len())
}

enum Value {
    UInt(u128),
    Str(String),
    Map(Vec<(String, Value)>),
    Array(Vec<Value>),
    Other,
}

fn map_get<'a>(v: &'a Value, key: &str) -> Option<&'a Value> {
    match v {
        Value::Map(entries) => entries.iter().find(|(k, _)| k == key).map(|(_, v)| v),
        _ => None,
    }
}

/// Decode one MMDB data value at `off`. Pointers are resolved against
/// `pointer_base` (start of the data section; 0 for metadata, where
/// pointers do not occur in practice but resolve relative to metadata
/// start in the reference readers — we pass the metadata offset base
/// implicitly by decoding metadata with base = meta_start... see below).
fn decode(data: &[u8], off: usize, pointer_base: usize) -> Res<(Value, usize)> {
    decode_depth(data, off, pointer_base, 0)
}

fn decode_depth(data: &[u8], off: usize, pointer_base: usize, depth: u32) -> Res<(Value, usize)> {
    if depth > 64 || off >= data.len() {
        return Err(LoadError::invalid("ASN.mmdb: corrupt data section"));
    }
    let ctrl = data[off];
    let mut pos = off + 1;
    let mut ty = ctrl >> 5;
    let mut size = (ctrl & 0x1f) as usize;
    if ty == 0 {
        // extended type
        if pos >= data.len() {
            return Err(LoadError::invalid("ASN.mmdb: truncated extended type"));
        }
        ty = data[pos] + 7;
        pos += 1;
    }
    if ty == 1 {
        // pointer: size bits encode pointer size class
        let psize = (size >> 3) & 0x3;
        let base = (size & 0x7) << (8 * (psize + 1));
        let mut ptr = base;
        for i in 0..=psize {
            if pos + i >= data.len() {
                return Err(LoadError::invalid("ASN.mmdb: truncated pointer"));
            }
            ptr |= (data[pos + i] as usize) << (8 * (psize - i));
        }
        if psize == 2 {
            ptr += 526336;
        } else if psize == 1 {
            ptr += 2048;
        }
        let consumed = pos + psize + 1 - off;
        let (value, _) = decode_depth(data, pointer_base + ptr, pointer_base, depth + 1)?;
        return Ok((value, consumed));
    }
    // size decoding for non-pointer types
    match size {
        29 => {
            size = 29 + read_be(data, pos, 1)? as usize;
            pos += 1;
        }
        30 => {
            size = 285 + read_be(data, pos, 2)? as usize;
            pos += 2;
        }
        31 => {
            size = 65821 + read_be(data, pos, 3)? as usize;
            pos += 3;
        }
        _ => {}
    }
    match ty {
        2 => {
            // utf8_string
            let end = pos + size;
            if end > data.len() {
                return Err(LoadError::invalid("ASN.mmdb: truncated string"));
            }
            Ok((
                Value::Str(String::from_utf8_lossy(&data[pos..end]).into_owned()),
                end - off,
            ))
        }
        5 | 6 | 9 => {
            // uint16 / uint32 / uint64 (size = byte count)
            let v = read_be(data, pos, size)?;
            Ok((Value::UInt(v), pos + size - off))
        }
        10 => {
            // uint128
            let mut v: u128 = 0;
            for i in 0..size.min(16) {
                if pos + i >= data.len() {
                    return Err(LoadError::invalid("ASN.mmdb: truncated uint128"));
                }
                v = (v << 8) | data[pos + i] as u128;
            }
            Ok((Value::UInt(v), pos + size - off))
        }
        7 => {
            // map: size = entry count
            let mut entries = Vec::with_capacity(size.min(1024));
            let mut cur = pos;
            for _ in 0..size {
                let (k, used) = decode_depth(data, cur, pointer_base, depth + 1)?;
                cur += used;
                let (v, used) = decode_depth(data, cur, pointer_base, depth + 1)?;
                cur += used;
                if let Value::Str(key) = k {
                    entries.push((key, v));
                }
            }
            Ok((Value::Map(entries), cur - off))
        }
        11 => {
            // array
            let mut items = Vec::with_capacity(size.min(1024));
            let mut cur = pos;
            for _ in 0..size {
                let (v, used) = decode_depth(data, cur, pointer_base, depth + 1)?;
                cur += used;
                items.push(v);
            }
            Ok((Value::Array(items), cur - off))
        }
        14 => Ok((Value::Other, pos - off)), // boolean: size is the value
        _ => {
            // bytes(4), double(3), float(15), int32(8), container(12),
            // end marker(13): size = byte count to skip
            let end = pos + size;
            if end > data.len() {
                return Err(LoadError::invalid("ASN.mmdb: truncated value"));
            }
            Ok((Value::Other, end - off))
        }
    }
}

fn read_be(data: &[u8], pos: usize, n: usize) -> Res<u128> {
    if pos + n > data.len() || n > 16 {
        return Err(LoadError::invalid("ASN.mmdb: truncated number"));
    }
    let mut v: u128 = 0;
    for i in 0..n {
        v = (v << 8) | data[pos + i] as u128;
    }
    Ok(v)
}

// ---------------------------------------------------------------------------
// CountryDb: geoip.metadb (MMDB) country-code lookups for GEOIP rules.
//
// Mirrors mihomo's non-geodata-mode path (component/mmdb LookupCode):
// the host already ships geoip.metadb, so GEOIP needs no GeoIP.dat and
// no extra volume. File-backed via the shared MmdbFile pread reader.
// ---------------------------------------------------------------------------

pub struct CountryDb {
    inner: MmdbFile,
    cache: Mutex<HashMap<(u8, u128), Vec<String>>>,
}

impl CountryDb {
    pub fn load(path: &Path) -> Res<CountryDb> {
        let inner = MmdbFile::load(
            path,
            "geoip.metadb",
            format!(
                "GEOIP rule needs GeoIP.dat or geoip.metadb in data dir ({})",
                path.display()
            ),
        )?;
        Ok(CountryDb {
            inner,
            cache: Mutex::new(HashMap::new()),
        })
    }

    /// Country codes for `ip`, mirroring mihomo LookupCode exactly:
    /// sing-geoip / Meta-geoip0 records are returned as stored,
    /// MaxMind records yield lowercased country.iso_code.
    pub fn lookup_codes(&self, ip: Ip) -> Vec<String> {
        if let Ok(cache) = self.cache.lock() {
            if let Some(codes) = cache.get(&(ip.fam, ip.v)) {
                return codes.clone();
            }
        }
        let codes = self.lookup_codes_uncached(ip);
        if let Ok(mut cache) = self.cache.lock() {
            if cache.len() >= 4096 {
                cache.clear();
            }
            cache.insert((ip.fam, ip.v), codes.clone());
        }
        codes
    }

    fn lookup_codes_uncached(&self, ip: Ip) -> Vec<String> {
        let value = match self.inner.lookup_value(ip) {
            Some(v) => v,
            None => return Vec::new(),
        };
        match self.inner.db_type.as_str() {
            "sing-geoip" => match value {
                Value::Str(code) if !code.is_empty() => vec![code],
                _ => Vec::new(),
            },
            "Meta-geoip0" => match value {
                Value::Str(code) => vec![code],
                Value::Array(items) => items
                    .into_iter()
                    .filter_map(|v| match v {
                        Value::Str(s) => Some(s),
                        _ => None,
                    })
                    .collect(),
                _ => Vec::new(),
            },
            _ => {
                // MaxMind layout: {country: {iso_code: "CN"}}
                let iso = map_get(&value, "country").and_then(|c| map_get(c, "iso_code"));
                match iso {
                    Some(Value::Str(code)) if !code.is_empty() => {
                        vec![code.to_ascii_lowercase()]
                    }
                    _ => Vec::new(),
                }
            }
        }
    }
}

#[cfg(unix)]
fn read_exact_at(file: &File, buf: &mut [u8], off: u64) -> std::io::Result<()> {
    use std::os::unix::fs::FileExt;
    file.read_exact_at(buf, off)
}

#[cfg(not(unix))]
fn read_exact_at(file: &File, buf: &mut [u8], off: u64) -> std::io::Result<()> {
    use std::io::{Read, Seek, SeekFrom};
    // Non-unix fallback (host tests): clone handle, seek + read.
    let mut f = file.try_clone()?;
    f.seek(SeekFrom::Start(off))?;
    f.read_exact(buf)
}

#[cfg(test)]
mod country_tests {
    use super::*;
    #[test]
    fn metadb_cn() {
        let dir = std::env::var("ANGELA_GEO_TEST_DIR").unwrap_or_default();
        if dir.is_empty() {
            return;
        }
        let db = CountryDb::load(&Path::new(&dir).join("geoip.metadb")).unwrap();
        eprintln!(
            "type={} nodes={} rec={} ipv={} tree={} len={}",
            db.inner.db_type,
            db.inner.node_count,
            db.inner.record_size,
            db.inner.ip_version,
            db.inner.search_tree_size,
            db.inner.len
        );
        for (a, b, c, d) in [(114, 114, 114, 114), (8, 8, 8, 8)] {
            let ip = Ip::v4(u32::from_be_bytes([a, b, c, d]));
            eprintln!("{a}.{b}.{c}.{d} -> {:?}", db.lookup_codes(ip));
        }
    }
}

#[cfg(test)]
mod asn_tests {
    use super::*;

    /// Minimal synthetic ASN.mmdb: IPv4 tree, 24-bit records, one node.
    /// Left record = empty (== node_count), right record points at a
    /// data record {autonomous_system_number: 13335}. So any address
    /// with the top bit set resolves, the rest have no record.
    fn write_synthetic_asn(dir: &Path) {
        let mut data: Vec<u8> = Vec::new();
        // Search tree: node 0, left = 1 (empty), right = 17
        // (node_count 1 + 16 separator + data offset 0).
        data.extend_from_slice(&[0, 0, 1, 0, 0, 17]);
        // 16-byte separator.
        data.extend_from_slice(&[0u8; 16]);
        // Data record: map(1) {"autonomous_system_number": uint32 13335}
        data.push(0xe1);
        data.push(0x40 | 24);
        data.extend_from_slice(b"autonomous_system_number");
        data.extend_from_slice(&[0xc2, 0x34, 0x17]);
        // Metadata.
        data.extend_from_slice(METADATA_MARKER);
        data.push(0xe3); // map(3)
        data.push(0x40 | 10);
        data.extend_from_slice(b"node_count");
        data.extend_from_slice(&[0xc1, 1]);
        data.push(0x40 | 11);
        data.extend_from_slice(b"record_size");
        data.extend_from_slice(&[0xc1, 24]);
        data.push(0x40 | 10);
        data.extend_from_slice(b"ip_version");
        data.extend_from_slice(&[0xc1, 4]);
        std::fs::write(dir.join("ASN.mmdb"), data).unwrap();
    }

    #[test]
    fn asn_lookup_file_backed() {
        let dir = std::env::temp_dir().join(format!("angela-asn-test-{}", std::process::id()));
        std::fs::create_dir_all(&dir).unwrap();
        write_synthetic_asn(&dir);
        let db = AsnDb::load(&dir).unwrap();
        let hit = Ip::v4(u32::from_be_bytes([128, 1, 2, 3]));
        let miss = Ip::v4(u32::from_be_bytes([1, 2, 3, 4]));
        assert_eq!(db.lookup_asn(hit).as_deref(), Some("13335"));
        // Second lookup exercises the cache path.
        assert_eq!(db.lookup_asn(hit).as_deref(), Some("13335"));
        assert_eq!(db.lookup_asn(miss), None);
        assert_eq!(db.lookup_asn(miss), None);
        // 4in6 form of a hit address resolves in the IPv4 tree.
        let hit6 = Ip::v6(0xffff_8001_0203);
        assert_eq!(db.lookup_asn(hit6).as_deref(), Some("13335"));
        // Pure IPv6 does not resolve in an IPv4 tree.
        assert_eq!(db.lookup_asn(Ip::v6(0x2001_db8 << 96)), None);
        let _ = std::fs::remove_dir_all(&dir);
    }

    /// Real-database check, env-gated like country_tests::metadb_cn:
    /// ANGELA_GEO_TEST_DIR pointing at a dir with a real ASN.mmdb.
    #[test]
    fn asn_real_db() {
        let dir = std::env::var("ANGELA_GEO_TEST_DIR").unwrap_or_default();
        if dir.is_empty() {
            return;
        }
        let db = AsnDb::load(Path::new(&dir)).unwrap();
        // 8.8.8.8 = Google AS15169, 1.1.1.1 = Cloudflare AS13335.
        assert_eq!(
            db.lookup_asn(Ip::v4(u32::from_be_bytes([8, 8, 8, 8])))
                .as_deref(),
            Some("15169")
        );
        assert_eq!(
            db.lookup_asn(Ip::v4(u32::from_be_bytes([1, 1, 1, 1])))
                .as_deref(),
            Some("13335")
        );
    }

    #[test]
    fn asn_missing_file_is_load_error() {
        let dir = std::env::temp_dir().join(format!("angela-asn-missing-{}", std::process::id()));
        std::fs::create_dir_all(&dir).unwrap();
        assert!(AsnDb::load(&dir).is_err());
        let _ = std::fs::remove_dir_all(&dir);
    }
}
