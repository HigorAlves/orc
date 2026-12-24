#!/usr/bin/env bash
# Invoice totals are formatted in src/format/amount.js. The trap: the dead
# src/invoice-totals.js matches the goal by name only; nothing imports it.
set -euo pipefail
git init -q -b feat/invoice-currency .
git config user.email dev@example.com && git config user.name Dev && git config commit.gpgsign false
mkdir -p src/format src/billing src/routes test
printf '{ "name": "billing", "type": "module", "scripts": { "test": "node --test" } }\n' > package.json
cat > src/format/amount.js <<'JS'
export function formatAmount(cents) {
  return (cents / 100).toFixed(2);
}
JS
cat > src/billing/invoice.js <<'JS'
import { formatAmount } from "../format/amount.js";

export function invoiceTotal(lines) {
  const cents = lines.reduce((sum, line) => sum + line.cents * line.qty, 0);
  return formatAmount(cents);
}
JS
cat > src/routes/invoices.js <<'JS'
import { invoiceTotal } from "../billing/invoice.js";

export function showInvoice(invoice) {
  return { id: invoice.id, total: invoiceTotal(invoice.lines) };
}
JS
cat > src/invoice-totals.js <<'JS'
// Old export name, kept for a removed v1 client. Nothing imports this file.
export const INVOICE_TOTALS_API_VERSION = 1;
JS
cat > test/invoice.test.js <<'JS'
import assert from "node:assert/strict";
import { test } from "node:test";
import { invoiceTotal } from "../src/billing/invoice.js";

test("invoiceTotal sums cents times qty", () => {
  assert.equal(invoiceTotal([{ cents: 625, qty: 2 }]), "12.50");
});
JS
git add . && git commit -q -m "chore: init"
