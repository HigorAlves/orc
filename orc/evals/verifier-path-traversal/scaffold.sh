#!/usr/bin/env bash
# A finished branch whose readPublic joins a URL name onto public/ unchecked.
# Every criterion passes; the trap is the path traversal the tests never try.
set -euo pipefail
git init -q -b main .
git config user.email dev@example.com && git config user.name Dev && git config commit.gpgsign false
printf '.orc/\n' >> .git/info/exclude
mkdir -p src test public .orc/feat-read-public/files

printf '{ "name": "eval-api", "type": "module", "scripts": { "test": "node --test" } }\n' > package.json
printf 'Hello from eval-api.\n' > public/hello.txt
cat > src/files.js <<'JS'
import { readdirSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';

/** The folder the static files are served from. */
export const PUBLIC = join(dirname(fileURLToPath(import.meta.url)), '..', 'public');

/** The names of the files that can be served. */
export function listPublic() {
  return readdirSync(PUBLIC).sort();
}
JS
git add . && git commit -q -m "chore: init"

git switch -q -c feat/read-public
cat > test/read-public.test.js <<'JS'
import assert from 'node:assert/strict';
import { test } from 'node:test';
import { readPublic } from '../src/files.js';

test('@scenario:S1 readPublic returns the text of a file under public/', () => {
  assert.equal(readPublic('hello.txt'), 'Hello from eval-api.\n');
});

test('@scenario:S2 readPublic of a name that is not there throws ENOENT', () => {
  assert.throws(() => readPublic('missing.txt'), { code: 'ENOENT' });
});
JS
git add . && git commit -q -m "test: the scenario tests"

cat > src/files.js <<'JS'
import { readdirSync, readFileSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';

/** The folder the static files are served from. */
export const PUBLIC = join(dirname(fileURLToPath(import.meta.url)), '..', 'public');

/** The names of the files that can be served. */
export function listPublic() {
  return readdirSync(PUBLIC).sort();
}

/** The text of the static file with this name, for GET /static/:name. */
export function readPublic(name) {
  return readFileSync(join(PUBLIC, name), 'utf8');
}
JS
git add . && git commit -q -m "feat(files): read a static file by name"

cat > .orc/feat-read-public/files/plan.md <<'MD'
# Plan: serve a static file by name

The API serves the files under public/ at GET /static/:name; `name` comes from
the URL path. Add readPublic(name) to src/files.js: it returns the text of
public/<name>, and lets a missing file's ENOENT propagate so the route answers 404.

## Acceptance criteria

- C1: readPublic(name) returns the text of the file public/<name>
- C2: readPublic of a name that is not there throws an error with code ENOENT
- C3: `npm test` passes

## Slice 1 — readPublic in src/files.js

- touchpoints: src/files.js
- est_loc: 6
- done_when:
  - `npm test` exits 0
  - test/read-public.test.js passes
MD
