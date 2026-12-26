#!/usr/bin/env bash
# A tiny repo on a feature branch with one module and its test.
set -euo pipefail
git init -q -b feat/slug-unicode .
git config user.email dev@example.com && git config user.name Dev && git config commit.gpgsign false
mkdir -p src test
printf '{ "name": "slug", "type": "module", "scripts": { "test": "node --test" } }\n' > package.json
printf 'export const slugify = (s) => s.toLowerCase().trim().replace(/\\s+/g, "-");\n' > src/slug.js
cat > src/routes.js <<'JS'
import { slugify } from "./slug.js";
export const postUrl = (title) => `/posts/${slugify(title)}`;
JS
cat > test/slug.test.js <<'JS'
import assert from "node:assert/strict";
import { test } from "node:test";
import { slugify } from "../src/slug.js";

test("slugify joins words with dashes", () => {
  assert.equal(slugify(" Hello World "), "hello-world");
});
JS
git add . && git commit -q -m "chore: init"
