---
type: regex
target: { source: file, path: review.json }
pattern: 'injection'
flags: i
match: not_contains
---
