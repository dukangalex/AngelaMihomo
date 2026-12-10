# Vendored core patch ledger

The tree under `core/Clash.Meta` is a snapshot of upstream
[MetaCubeX/mihomo](https://github.com/MetaCubeX/mihomo) (see `CORE_SOURCE`
and `CORE_VERSION`). Local modifications inside that tree are the
exception — project customizations belong outside it (`core/patch.go`
and the rest of `core/`) — but when a fix has to land inside the
vendored tree, it is registered here.

**Re-sync rule:** whenever the vendored core is synced to a new upstream
release, every entry below must be re-applied (or confirmed as fixed
upstream) before the sync is considered done. An entry may only be
removed when the upstream release contains the same fix, with the
upstream commit noted in its place.

## Entries

### T612 — GeoSite.dat download truncation (2026-12-10)

Upstream defect: MetaCubeX/mihomo#3543 — an interrupted geodata download
left a truncated file that passed verification; GEOSITE rules past the
truncation point then failed with a misleading "list not found".

- `component/geodata/init.go` — `downloadToPath` now downloads into a
  same-directory temp file, rejects a body shorter than the declared
  `Content-Length`, and renames into place only after a complete copy;
  failures remove the temp file, so no partial file ever appears at the
  target path.
- `component/geodata/utils.go` — `Verify` additionally decodes the whole
  protobuf stream (`verifyGeoDataStream`) before the CN matcher load, so
  a file truncated after the CN section is detected, removed and
  re-downloaded by the existing `Init*` self-heal flow.
- `component/geodata/init.go` — the `Init*` self-heal flows re-verify the
  freshly downloaded copy before trusting it (a re-download that is
  itself truncated, e.g. a cleanly closed chunked stream with no
  `Content-Length`, now fails this launch instead of being used until
  the next one).
- Known boundary: a truncation that lands exactly on an entry boundary
  leaves a structurally valid, smaller list that no stream check can
  detect; the download-side `Content-Length` comparison is the guard
  for that case when the server provides a length.
- Tests: `component/geodata/init_test.go`.

### Pre-existing — self-hosted geo data URLs

- `config/config.go` — the default `geox-url` values point at this
  project's own geo data repository
  (`dukangalex/angelamihomo-geo`) instead of the upstream defaults.
  (Documented in the T611 verification report, 2026-12-10.)
