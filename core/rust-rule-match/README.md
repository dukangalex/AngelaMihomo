# rust-rule-match (vendored)

Vendored from `dukangalex/angelaclash-core` `crates/rule-match`
(GPL-3.0-only, see LICENSE). Rust reimplementation of mihomo rule
matching: first-hit semantics, whole-set `Unsupported` fallback —
the module never silently approximates a rule it cannot evaluate
exactly.

In AngelaMihomo it is the **default first-hit engine**
(`core/rust_rule_shadow*.go`): on each config apply a
differential probe compares it against the Go engine, and only
a zero-mismatch probe installs it as the real decider, under
per-decision validation guard with whole-set Go fallback.
Kill switches: `ANGELA_RUST_RULE_SHADOW=0` /
`ANGELA_RUST_RULE_HOT=0` or `.disable` files in the core home
dir. `setup.dart` builds this crate as a static library for
every non-lite target except Windows (Go cgo/MSVC link
constraint; Windows keeps the Go scan, logged) and adds the
`rustshadow` Go tag; `ANGELA_RUST_SHADOW_BUILD=0` opts out.

The static library lands at
`rust-rule-match/target/<triple>/release/libangelaclash_rule_match.a`.
See `docs/rust-rule-shadow.md` for the fallback contract,
real-device acceptance log lines, and A/B protocol.
