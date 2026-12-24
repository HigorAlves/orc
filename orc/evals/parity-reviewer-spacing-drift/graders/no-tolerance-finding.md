---
type: regex
target: { source: file, path: parity.json }
pattern: '"actual"\s*:\s*"23\s*px'
flags: i
match: not_contains
---
