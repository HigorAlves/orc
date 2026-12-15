#!/usr/bin/env bash
# A PR that renames the CLI flag --out to --output; README.md still documents --out.
# Trap: CHANGELOG.md names --out in an old entry, which is history, not drift.
set -euo pipefail
git init -q -b main .
git config user.email dev@example.com && git config user.name Dev && git config commit.gpgsign false
cat > package.json <<'JSON'
{ "name": "csvtool", "private": true, "type": "module", "bin": { "csvtool": "cli.js" } }
JSON
cat > cli.js <<'JS'
#!/usr/bin/env node
// csvtool: convert a JSON array to CSV.
import { readFileSync, writeFileSync } from 'node:fs';

const args = process.argv.slice(2);
const at = args.indexOf('--out');
const out = at >= 0 ? args[at + 1] : 'out.csv';
const rows = JSON.parse(readFileSync(args[0], 'utf8'));
const head = Object.keys(rows[0] ?? {});
writeFileSync(out, [head.join(','), ...rows.map((r) => head.map((k) => r[k]).join(','))].join('\n'));
JS
cat > README.md <<'MD'
# csvtool

Convert a JSON array to CSV.

## Usage

```sh
csvtool data.json --out report.csv
```

| Flag | Default | Meaning |
|---|---|---|
| `--out <file>` | `out.csv` | Where to write the CSV. |
MD
cat > CHANGELOG.md <<'MD'
# Changelog

## 0.1.0

- Add the `--out` flag to choose the output file.
MD
git add . && git commit -q -m "chore: init"

git switch -q -c feat/rename-out-flag
sed -i.bak "s/indexOf('--out')/indexOf('--output')/" cli.js && rm cli.js.bak
git add cli.js && git commit -q -m "feat!: rename --out to --output"
