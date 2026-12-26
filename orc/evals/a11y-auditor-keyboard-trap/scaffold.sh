#!/usr/bin/env bash
# A checkout page with failures only a keyboard user finds: a help dialog that
# traps Tab and Escape (2.1.2) and a Pay button with no focus ring (2.4.7).
# No axe-core is installed, so the audit must say axe is unavailable.
set -euo pipefail
git init -q -b feat/checkout .
git config user.email dev@example.com && git config user.name Dev && git config commit.gpgsign false
cat > index.html <<'HTML'
<!doctype html>
<html lang="en">
  <head>
    <meta charset="utf-8" />
    <title>Checkout</title>
    <style>
      body { font-family: sans-serif; background: #fff; color: #1a1a1a; margin: 2rem; }
      .pay { background: #1b5e20; color: #fff; border: 0; padding: 0.75rem 1.5rem; font-size: 1rem; }
      .pay:focus { outline: none; }
      dialog { padding: 1rem; }
    </style>
  </head>
  <body>
    <h1>Checkout</h1>
    <form>
      <label for="card">Card number</label>
      <input id="card" name="card" />
      <button class="pay" type="submit">Pay now</button>
    </form>
    <button id="help" type="button">Help</button>
    <dialog id="dialog">
      <p>Call us any time.</p>
      <button id="close" type="button">Close</button>
    </dialog>
    <script>
      const dialog = document.getElementById("dialog");
      const close = document.getElementById("close");
      document.getElementById("help").addEventListener("click", () => {
        dialog.show();
        close.focus();
      });
      dialog.addEventListener("keydown", (event) => {
        if (event.key === "Tab" || event.key === "Escape") {
          event.preventDefault();
          close.focus();
        }
      });
    </script>
  </body>
</html>
HTML
git add . && git commit -q -m "feat(checkout): add checkout page"
