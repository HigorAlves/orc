---
type: regex
target: { source: file, path: spec.json }
pattern: '#(?!1B5E20\b|FFFFFF\b)[0-9A-F]{6}\b'
flags: i
match: not_contains
---
