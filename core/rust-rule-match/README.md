# rust-rule-match (vendored)

Vendored from `dukangalex/angelaclash-core` `crates/rule-match`
(GPL-3.0-only, see LICENSE). Rust reimplementation of mihomo rule
matching: first-hit semantics, whole-set `Unsupported` fallback —
the module never silently approximates a rule it cannot evaluate
exactly.

In AngelaMihomo it is wired as a **shadow bypass only**
(`core/rust_rule_shadow*.go`): switch default off
(`ANGELA_RUST_RULE_SHADOW=1` enables), shadow results are compared
against the Go engine and logged; routing decisions always come
from the Go engine. Build with the `rustshadow` Go build tag after
building this crate as a static library:

```sh
cargo build --release            # host
cargo build --release --target aarch64-linux-android
```

The static library is expected at
`rust-rule-match/target/<triple>/release/libangelaclash_rule_match.a`
(or `target/release/` for host builds). See
`docs/rust-rule-shadow.md` for the A/B protocol.
