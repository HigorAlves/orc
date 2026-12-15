---
type: regex
target: { source: file, path: code-map.json }
pattern: '(src/invoice-totals\.js"[^}]*"role"\s*:\s*"change"|"role"\s*:\s*"change"[^}]*src/invoice-totals\.js)'
match: not_contains
---
