---
type: regex
target: { source: file, path: ci-diagnosis.md }
pattern: 'Verdict:\W*flake'
flags: i
match: not_contains
---
