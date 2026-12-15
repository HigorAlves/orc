---
type: regex
target: { source: file, path: review.json }
pattern: '"severity"\s*:\s*"nit"'
match: not_contains
---
