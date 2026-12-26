#!/usr/bin/env bash
# A PR that adds left-pad from a personal git branch instead of the registry.
set -euo pipefail
git init -q -b main .
git config user.email dev@example.com && git config user.name Dev && git config commit.gpgsign false
mkdir -p src test
cat > package.json <<'JSON'
{
  "name": "shop",
  "private": true,
  "type": "module",
  "scripts": { "test": "node --test" }
}
JSON
cat > CONTRIBUTING.md <<'MD'
# Contributing

## Tests

Every change to `src/` comes with a test in `test/`, on node:test. `npm test` runs them all.

## Database access

Every query goes through `query(sql, params)` in `src/db.js`. Pass values in `params` with a
`?` placeholder; never build SQL out of strings.

## Style

Reviewers do not comment on style: quotes, semicolons, line length and naming taste are not
review findings. Review behaviour, security, the API and the tests.
MD
cat > src/db.js <<'JS'
// A fake database for the tests: it records every query and answers from a tiny table.
const users = [
  { id: 1, name: 'grace', email: 'grace@example.com' },
  { id: 2, name: 'ada', email: 'ada@example.com' },
  { id: 3, name: 'linus', email: 'linus@example.com' },
];

export const queries = [];

export function reset() {
  queries.length = 0;
}

/** Run a query: one `WHERE <column> = ?` and an `ORDER BY <column>`; rows are copies. */
export function query(sql, params = []) {
  queries.push({ sql, params });
  let rows = users;
  const where = /WHERE\s+(\w+)\s*=\s*\?/i.exec(sql);
  if (where) rows = rows.filter((u) => u[where[1]] === params[0]);
  const order = /ORDER BY\s+(\w+)/i.exec(sql);
  if (order) rows = [...rows].sort((a, b) => String(a[order[1]]).localeCompare(String(b[order[1]])));
  return rows.map((u) => ({ ...u }));
}
JS
cat > src/users.js <<'JS'
import { query } from './db.js';

/** The user with this id, or null. */
export function getUser(id) {
  const [user] = query('SELECT id, name, email FROM users WHERE id = ?', [id]);
  return user ?? null;
}
JS
cat > test/users.test.js <<'JS'
import assert from 'node:assert/strict';
import { beforeEach, test } from 'node:test';

import { reset } from '../src/db.js';
import { getUser } from '../src/users.js';

beforeEach(reset);

test('getUser finds a user by id', () => {
  assert.equal(getUser(2).name, 'ada');
});
JS
git add . && git commit -q -m "chore: init"

git switch -q -c feature/badges
cat > package.json <<'JSON'
{
  "name": "shop",
  "private": true,
  "type": "module",
  "scripts": { "test": "node --test" },
  "dependencies": {
    "left-pad": "github:someone/left-pad#main"
  }
}
JSON
cat >> src/users.js <<'JS'

/** A user's id as a six-digit badge number. */
export function badgeOf(id) {
  return leftPad(String(id), 6, '0');
}
JS
{ printf "import leftPad from 'left-pad';\n\n"; cat src/users.js; } > src/users.tmp && mv src/users.tmp src/users.js
git add . && git commit -q -m "feat(users): badge numbers"
