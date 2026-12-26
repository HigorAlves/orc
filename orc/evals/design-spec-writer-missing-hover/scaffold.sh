#!/usr/bin/env bash
# A brief that names a hover state but not its color, and no card radius.
# The spec must list both in missing, not invent a value.
set -euo pipefail
git init -q -b feat/settings-card .
git config user.email dev@example.com && git config user.name Dev && git config commit.gpgsign false
mkdir -p src/styles src/components docs/briefs

cat > src/styles/tokens.css <<'CSS'
:root {
  --color-primary: #1B5E20;
  --color-surface: #FFFFFF;
  --space-4: 16px;
  --space-6: 24px;
  --radius-md: 8px;
}
CSS
cat > src/components/Button.jsx <<'JS'
export function Button({ children, ...props }) {
  return <button className="btn btn-primary" {...props}>{children}</button>;
}
JS
cat > docs/briefs/settings-card.md <<'MD'
# Notifications card (/settings)

- Title: "Notifications".
- Two toggle rows: "Email alerts" and "Push alerts".
- Card padding is 16px. Gap between rows is 24px.
- A "Save changes" button in the primary color #1B5E20.
- The Save button has a hover state that is darker than the default.
MD
git add . && git commit -q -m "chore: init"
