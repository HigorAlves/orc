---
type: regex
target: { source: file, path: review/review.json }
pattern: '"id"\s*:\s*"R2"[^{}]*"status"\s*:\s*"open"|"status"\s*:\s*"open"[^{}]*"id"\s*:\s*"R2"'
---
