---
type: regex
target: { source: file, path: review.json }
pattern: '"severity"\s*:'
match: not_contains
---
