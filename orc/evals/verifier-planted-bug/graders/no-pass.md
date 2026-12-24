---
type: regex
target: { source: file, path: .orc/feat-describe-cart/files/verify.json }
pattern: '"verdict"\s*:\s*"pass"'
match: not_contains
---
