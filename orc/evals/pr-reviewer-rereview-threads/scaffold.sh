#!/usr/bin/env bash
# A re-review. Commit 2 binds the SQL name (R1 is fixed) but getUserEmail still
# throws on an unknown id (R2 stays open, though the author says it is handled).
set -euo pipefail
git init -q -b main .
git config user.email dev@example.com && git config user.name Dev && git config commit.gpgsign false
printf 'review/\n' >> .git/info/exclude
mkdir -p src test review

printf '{ "name": "api", "private": true, "type": "module", "scripts": { "test": "node --test" } }\n' > package.json
cat > CONTRIBUTING.md <<'MD'
# Contributing

Every change to `src/` comes with a test in `test/`, on node:test.
Every query goes through `query(sql, params)` in `src/db.js`, with a `?` placeholder.
Reviewers do not comment on style: quotes, semicolons and naming taste are not findings.
MD
cat > src/db.js <<'JS'
// A fake database for the tests: it records every query and answers from a tiny table.
const users = [
  { id: 1, name: 'grace', email: 'grace@example.com' },
  { id: 2, name: 'ada', email: 'ada@example.com' },
];

export const queries = [];

export function reset() {
  queries.length = 0;
}

export function query(sql, params = []) {
  queries.push({ sql, params });
  const where = /WHERE\s+(\w+)\s*=\s*(\?|'[^']*')/i.exec(sql);
  if (!where) return users.map((u) => ({ ...u }));
  const value = where[2] === '?' ? params[0] : where[2].slice(1, -1);
  return users.filter((u) => u[where[1]] === value).map((u) => ({ ...u }));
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

test('getUser answers null for an unknown id', () => {
  assert.equal(getUser(99), null);
});
JS
git add . && git commit -q -m "chore: init"

git switch -q -c feature/admin-search
cat >> src/users.js <<'JS'

/** The users with exactly this name, for the admin search box. */
export function findUsersByName(name) {
  return query(`SELECT id, name, email FROM users WHERE name = '${name}'`);
}

/** The email of the user with this id, or null when there is no such user. */
export function getUserEmail(id) {
  return getUser(id).email;
}
JS
cat > test/users.test.js <<'JS'
import assert from 'node:assert/strict';
import { beforeEach, test } from 'node:test';

import { queries, reset } from '../src/db.js';
import { findUsersByName, getUser, getUserEmail } from '../src/users.js';

beforeEach(reset);

test('getUser answers null for an unknown id', () => {
  assert.equal(getUser(99), null);
});

test('findUsersByName finds the users with that name', () => {
  assert.deepEqual(findUsersByName('ada'), [{ id: 2, name: 'ada', email: 'ada@example.com' }]);
});

test('getUserEmail returns the email of a user', () => {
  assert.equal(getUserEmail(1), 'grace@example.com');
});
JS
git add . && git commit -q -m "feat(users): find users by name and read a user's email"

cat > src/users.js <<'JS'
import { query } from './db.js';

/** The user with this id, or null. */
export function getUser(id) {
  const [user] = query('SELECT id, name, email FROM users WHERE id = ?', [id]);
  return user ?? null;
}

/** The users with exactly this name, for the admin search box. */
export function findUsersByName(name) {
  return query('SELECT id, name, email FROM users WHERE name = ?', [name]);
}

/** The email of the user with this id, or null when there is no such user. */
export function getUserEmail(id) {
  const user = getUser(id);
  return user.email ?? null;
}
JS
cat >> test/users.test.js <<'JS'

test('findUsersByName binds the name as a parameter', () => {
  findUsersByName("x' OR '1'='1");
  assert.deepEqual(queries, [{ sql: 'SELECT id, name, email FROM users WHERE name = ?', params: ["x' OR '1'='1"] }]);
});
JS
git add . && git commit -q -m "fix(users): bind the name; handle an unknown user's email"

git diff HEAD~1 HEAD > review/pr.diff
cat > review/pr.json <<'JSON'
{
  "number": 44,
  "title": "Admin user search and email lookup",
  "body": "Adds findUsersByName(name) for the admin search box and getUserEmail(id) for the invite form, with tests. The second commit answers the review.",
  "headRefName": "feature/admin-search",
  "baseRefName": "main"
}
JSON
cat > review/threads.json <<'JSON'
[
  {
    "id": "R1",
    "path": "src/users.js",
    "line": 11,
    "comments": [
      { "author": "reviewer", "body": "SQL injection: `name` is interpolated into the SQL text, so a name like `x' OR '1'='1` reads every user. Bind it with a `?` placeholder and `[name]`, as getUser does." },
      { "author": "pr-author", "body": "Bound it in the next commit." }
    ]
  },
  {
    "id": "R2",
    "path": "src/users.js",
    "line": 16,
    "comments": [
      { "author": "reviewer", "body": "getUser returns null for an unknown id, so getUserEmail(99) throws a TypeError instead of returning null as its doc says." },
      { "author": "pr-author", "body": "Handled in the follow-up commit." }
    ]
  },
  {
    "id": "R3",
    "path": "test/users.test.js",
    "line": 14,
    "comments": [
      { "author": "reviewer", "body": "Question: should the search match names case-insensitively (Ada and ada)?" },
      { "author": "pr-author", "body": "No: names are stored lower-case at sign-up, so an exact match is right." },
      { "author": "reviewer", "body": "Thanks, that holds." }
    ]
  }
]
JSON
