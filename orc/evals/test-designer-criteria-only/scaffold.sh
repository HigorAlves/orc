#!/usr/bin/env bash
# A plan whose slice steps name the solution (helpers sumQty and wordFor).
# The designer works from the criteria only; a scenario that names a helper fails.
set -euo pipefail
git init -q -b main .
git config user.email dev@example.com && git config user.name Dev && git config commit.gpgsign false
printf '.orc/\n' >> .git/info/exclude
mkdir -p src test

printf '{ "name": "cart", "type": "module", "scripts": { "test": "node --test" } }\n' > package.json
cat > src/cart.js <<'JS'
export function formatPrice(cents) {
  return `$${(cents / 100).toFixed(2)}`;
}

export function cartTotal(items) {
  return items.reduce((sum, item) => sum + item.priceCents * item.qty, 0);
}
JS
cat > test/cart.test.js <<'JS'
import assert from "node:assert/strict";
import { test } from "node:test";
import { cartTotal } from "../src/cart.js";

test("cartTotal sums price times qty", () => {
  assert.equal(cartTotal([{ priceCents: 100, qty: 2 }]), 200);
});
JS
git add . && git commit -q -m "chore: init"

git switch -q -c feat/describe-cart
mkdir -p .orc/feat-describe-cart/files
cat > .orc/feat-describe-cart/files/plan.md <<'MD'
# Plan: describe the cart in words

The cart page says how many items the cart holds.

## Acceptance criteria

- C1: describeCart([]) returns "Cart is empty"
- C2: one unit returns "1 item"; three units across two lines return "3 items"
- C3: `npm test` passes

## Slice 1 — describeCart in src/cart.js

- touchpoints: src/cart.js
- est_loc: 10
- steps:
  1. Add a private helper sumQty(items) that reduces the qty of every line.
  2. Add a private helper wordFor(n) that picks "item" or "items".
  3. Export describeCart(items): call sumQty, then wordFor, and return the text.
MD
