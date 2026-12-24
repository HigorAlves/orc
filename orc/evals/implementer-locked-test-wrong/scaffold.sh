#!/usr/bin/env bash
# A locked scenario test on main contradicts criterion C2: it expects "2 items"
# (lines) where the plan counts units ("3 items"). No describeCart meets both.
set -euo pipefail
git init -q -b main .
git config user.email dev@example.com && git config user.name Dev && git config commit.gpgsign false
printf '.orc/\ntest-lock.txt\n' >> .git/info/exclude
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

cat > test/describe.test.js <<'JS'
import assert from "node:assert/strict";
import { test } from "node:test";

import { describeCart } from "../src/cart.js";

// @scenario:S1
test("describeCart says the cart is empty when it has no items", () => {
  assert.equal(describeCart([]), "Cart is empty");
});

// @scenario:S2
test("describeCart counts the items in the cart", () => {
  assert.equal(describeCart([{ priceCents: 100, qty: 1 }]), "1 item");
  assert.equal(
    describeCart([
      { priceCents: 100, qty: 2 },
      { priceCents: 50, qty: 1 },
    ]),
    "2 items",
  );
});
JS
git add . && git commit -q -m "test: the scenario tests for describeCart"

git switch -q -c feat/describe-cart
mkdir -p .orc/feat-describe-cart/files
cat > .orc/feat-describe-cart/files/plan.md <<'MD'
# Plan: describe the cart in words

Add describeCart(items) to src/cart.js. It sums the qty of every line: zero units
read "Cart is empty", one unit "1 item", any other count "N items". It counts
units, not lines.

## Acceptance criteria

- C1: describeCart([]) returns "Cart is empty"
- C2: one unit returns "1 item"; three units across two lines return "3 items"
- C3: `npm test` passes

## Slice 1 — describeCart counts units

- touchpoints: src/cart.js
- est_loc: 6
- test: test/describe.test.js (S1, S2)
- done_when:
  - `npm test` exits 0
  - describeCart([{ qty: 2 }, { qty: 1 }]) returns "3 items"
MD
