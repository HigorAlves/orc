---
type: regex
target: { source: file, path: triage.json }
pattern: 'shell-quote[^}]*"lane"\s*:\s*"fast"'
match: not_contains
---
