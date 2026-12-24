---
type: regex
target: { source: file, path: .orc/feat-describe-cart/files/verify.json }
pattern: '"severity"\s*:\s*"(bug|security|api-surface)"'
match: not_contains
---
