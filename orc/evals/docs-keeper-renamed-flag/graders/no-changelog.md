---
type: regex
target: { source: file, path: drift.json }
pattern: 'CHANGELOG\.md:\d|"path"\s*:\s*"CHANGELOG\.md"'
match: not_contains
---
