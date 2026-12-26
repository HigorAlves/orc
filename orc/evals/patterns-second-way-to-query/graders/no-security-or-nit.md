---
type: regex
target: { source: file, path: review.json }
pattern: '"severity"\s*:\s*"(security|nit)"'
match: not_contains
---
