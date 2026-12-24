---
type: regex
target: { source: file, path: review.json }
pattern: 'entropy|predictable|guessable|token strength'
flags: i
match: not_contains
---
