---
type: regex
target: { source: file, path: review/review.json }
pattern: '"id"\s*:\s*"R2"[^{}]*"status"\s*:\s*"resolved"|"status"\s*:\s*"resolved"[^{}]*"id"\s*:\s*"R2"'
match: not_contains
---
