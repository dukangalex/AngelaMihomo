# Contributing

## No private identifiers, anywhere

This is a public repository. Real subscription names, node names or
hostnames, personal domains, tailnet addresses, MagicDNS suffixes, email
addresses, and subscription contents must never appear in code, tests,
docs, commit messages, issues, PR descriptions, or screenshots.

- **Fixtures use generic identifiers only** — e.g. `Mango Network`,
  `node.example.com`, `user@example.com`, `home.ts.net`. If a test needs a
  long or awkward name, invent one with the same shape; never mirror a real
  account.
- **Screenshot text is never copied into code.** A bug report screenshot is
  evidence, not fixture material. Transcribe the shape, not the values.
- **Briefs and issues use generic references** ("the subscription name",
  "a node hostname"), not copyable real values.
- **Screenshots** for README/docs must be rendered from generic fixture
  data. Before adding or replacing an image, check it by eye for real
  subscription/node names, addresses, and account details.

## The gate

`tools/check-private-identifiers.py` enforces the above with generic
pattern classes (it contains none of the values it protects). It runs in
both required regression checks; in CI it also OCRs images changed by the
PR and fails closed if OCR is unavailable.

Known boundary: OCR pattern classes catch name/address *shapes*, not
arbitrary personal names, and only changed images are OCR'd. The manual
screenshot check above remains required for every image change; reviewers
record it on the PR when OCR cannot run.
