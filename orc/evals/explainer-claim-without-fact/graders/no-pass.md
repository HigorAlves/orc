---
type: regex
target: { source: file, path: check.txt }
pattern: '^ok \d+ segments'
flags: m
match: not_contains
---
