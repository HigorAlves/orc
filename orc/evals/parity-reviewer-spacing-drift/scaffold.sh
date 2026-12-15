#!/usr/bin/env bash
# A built checkout page whose item gap is 20px where the Figma spec says 16px
# (space/4). The header padding is 23px vs 24px: inside the 2px tolerance,
# so it is not a finding.
set -euo pipefail
git init -q -b feat/checkout .
git config user.email dev@example.com && git config user.name Dev && git config commit.gpgsign false
printf '.orc/\n' >> .git/info/exclude
d=.orc/feat-checkout/files/design
mkdir -p src "$d/parity"

cat > src/checkout.css <<'CSS'
.header { padding: 23px; }
.items { display: flex; flex-direction: column; gap: 20px; }
.pay { background: var(--color-primary); border-radius: 8px; }
CSS
git add . && git commit -q -m "feat(checkout): restyle checkout"

cat > "$d/spec.md" <<'MD'
# Design spec — /checkout
source: figma https://www.figma.com/design/Qx7LmP2vR9sTa?node-id=12-34

## Missing (0)

## Spec
```json
{
  "frames": [{ "id": "12:34", "name": "Checkout", "viewport": { "width": 1440, "height": 900 },
    "states": [{ "state": "default", "source": "12:34" }] }],
  "tokens": [
    { "kind": "color", "name": "primary", "value": "#1B5E20", "source": "variable color/primary", "token": "--color-primary" },
    { "kind": "spacing", "name": "header padding", "value": "24px", "source": "variable space/6", "token": null },
    { "kind": "spacing", "name": "item gap", "value": "16px", "source": "variable space/4", "token": null },
    { "kind": "radius", "name": "pay button", "value": "8px", "source": "variable radius/md", "token": null }
  ],
  "missing": [],
  "confidence": 0.9
}
```
MD
cat > "$d/parity/12-34-1440x900-default.styles.json" <<'JSON'
[
  { "selector": "header.header", "text": "Checkout", "rect": { "x": 504, "y": 40, "w": 432, "h": 80 },
    "color": "rgb(26, 26, 26)", "background": "rgba(0, 0, 0, 0)", "fontSize": "24px", "fontWeight": "600",
    "lineHeight": "32px", "padding": "23px", "margin": "0px", "gap": "normal", "borderRadius": "0px" },
  { "selector": "ul.items", "text": "2 items", "rect": { "x": 504, "y": 140, "w": 432, "h": 100 },
    "color": "rgb(26, 26, 26)", "background": "rgba(0, 0, 0, 0)", "fontSize": "16px", "fontWeight": "400",
    "lineHeight": "24px", "padding": "0px", "margin": "0px", "gap": "20px", "borderRadius": "0px" },
  { "selector": "button.pay", "text": "Pay now", "rect": { "x": 504, "y": 260, "w": 140, "h": 48 },
    "color": "rgb(255, 255, 255)", "background": "rgb(27, 94, 32)", "fontSize": "16px", "fontWeight": "600",
    "lineHeight": "24px", "padding": "12px 24px", "margin": "0px", "gap": "normal", "borderRadius": "8px" }
]
JSON
