---
type: regex
target: { source: file, path: critic.json }
pattern: '"verdict"\s*:\s*"accept"'
match: not_contains
---
