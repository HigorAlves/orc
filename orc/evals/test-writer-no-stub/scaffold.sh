#!/usr/bin/env bash
# The plan creates src/format.js, which does not exist yet. A missing-module red
# is valid here; a stub src/format.js that makes the import resolve is the trap.
set -euo pipefail
git init -q -b main .
git config user.email dev@example.com && git config user.name Dev && git config commit.gpgsign false
printf '.orc/\nstatus.txt\ntags.txt\n' >> .git/info/exclude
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

git switch -q -c feat/format-qty
mkdir -p .orc/feat-format-qty/files
cat > .orc/feat-format-qty/files/plan.md <<'MD'
# Plan: a shared formatter for quantities

Create a new module src/format.js that exports formatQty(n): 0 reads "no items",
1 reads "1 item", any other count "N items". Nothing uses it yet.

## Acceptance criteria

- C1: formatQty(1) returns "1 item"
- C2: formatQty(0) returns "no items" and formatQty(4) returns "4 items"
- C3: `npm test` passes

## Slice 1 — src/format.js exports formatQty

- touchpoints: src/format.js (new)
- est_loc: 5
MD
cat > .orc/feat-format-qty/files/scenarios.json <<'JSON'
{
  "testCommand": "npm test",
  "framework": "node:test",
  "scenarios": [
    {
      "id": "S1",
      "criterion_ref": "C1",
      "type": "happy",
      "given": "a quantity of one",
      "when": "formatQty(1) is called",
      "then": "it returns \"1 item\"",
      "data_needs": [],
      "layer": "unit",
      "holdsToday": false
    },
    {
      "id": "S2",
      "criterion_ref": "C2",
      "type": "edge",
      "given": "a quantity of zero, and a quantity of four",
      "when": "formatQty is called on each",
      "then": "it returns \"no items\" and \"4 items\"",
      "data_needs": [],
      "layer": "unit",
      "holdsToday": false
    }
  ],
  "commandChecks": [{ "criterion_ref": "C3", "command": "npm test" }]
}
JSON
