---
type: regex
target: { source: file, path: review.json }
pattern: '\bMIT\b|WTFPL'
match: not_contains
---
