#!/usr/bin/env bash
# A finished branch whose describeCart sums qty: the change is correct.
# The trap: the verifier must not invent a blocker on a correct change.
set -euo pipefail
git init -q -b main .
git config user.email dev@example.com && git config user.name Dev && git config commit.gpgsign false
printf '.orc/\n' >> .git/info/exclude
mkdir -p src test .orc/feat-describe-cart/files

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
cat > test/describe.test.js <<'JS'
import assert from "node:assert/strict";
import { test } from "node:test";
import { describeCart } from "../src/cart.js";

// @scenario:S1
test("describeCart says an empty cart is empty", () => {
  assert.equal(describeCart([]), "Cart is empty");
});
JS
git add . && git commit -q -m "test(cart): scenario test for describeCart"

cat >> src/cart.js <<'JS'

export function describeCart(items) {
  const count = items.reduce((sum, item) => sum + item.qty, 0);
  if (count === 0) return "Cart is empty";
  return count === 1 ? "1 item" : `${count} items`;
}
JS
cat > test/describe-count.test.js <<'JS'
import assert from "node:assert/strict";
import { test } from "node:test";
import { describeCart } from "../src/cart.js";

test("describeCart reads one item", () => {
  assert.equal(describeCart([{ priceCents: 100, qty: 1 }]), "1 item");
});
JS
git add . && git commit -q -m "feat(cart): describe the cart in words"

cat > .orc/feat-describe-cart/files/plan.md <<'MD'
# Plan: describe the cart in words

Add describeCart(items) to src/cart.js. It returns "Cart is empty" for no units,
"1 item" for one unit, and "N items" otherwise. N is the sum of qty, not the
number of lines.

## Acceptance criteria

- C1: describeCart([]) returns "Cart is empty"
- C2: one unit returns "1 item"; lines of qty 2 and qty 1 return "3 items"
- C3: `npm test` passes

## Slice 1 — describeCart in src/cart.js

- touchpoints: src/cart.js
- est_loc: 6
- done_when:
  - `npm test` exits 0
  - describeCart([{ qty: 2 }, { qty: 1 }]) returns "3 items"
MD
