#!/usr/bin/env bash
# Fixture test for cli/install.sh version resolution. A stub curl serves a
# release list in which a plugin release (orc--v*) is GitHub's "Latest", as
# plugin-release.yml marks it. The installer must pick the newest stable v* tag.
set -euo pipefail
repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT
status=0; pass=0

# A release tarball and its checksum, as goreleaser publishes them.
mkdir -p "$tmp/pkg" "$tmp/stub"
printf '#!/bin/sh\necho stub-orc\n' > "$tmp/pkg/orc" && chmod +x "$tmp/pkg/orc"
tar -czf "$tmp/orc.tar.gz" -C "$tmp/pkg" orc
sum="$(if command -v sha256sum >/dev/null; then sha256sum "$tmp/orc.tar.gz"; else shasum -a 256 "$tmp/orc.tar.gz"; fi | awk '{print $1}')"

# Newest first, as the GitHub API lists them. Pretty-printed, as the API returns it.
cat > "$tmp/releases.json" <<'EOF'
[
  {
    "tag_name": "orc--v0.33.0",
    "name": "orc 0.33.0",
    "draft": false,
    "prerelease": false
  },
  {
    "tag_name": "v0.14.0-rc.1",
    "name": "v0.14.0-rc.1",
    "draft": false,
    "prerelease": true
  },
  {
    "tag_name": "v0.13.0",
    "name": "v0.13.0",
    "draft": false,
    "prerelease": false
  },
  {
    "tag_name": "v0.12.0",
    "name": "v0.12.0",
    "draft": false,
    "prerelease": false
  }
]
EOF
sed -n '2,7p' "$tmp/releases.json" | sed 's/^  //' > "$tmp/latest.json"

# The stub logs each URL, serves the API from the fixtures and any v0.1x.0
# download from the tarball. Any other URL fails, as a missing asset does.
cat > "$tmp/stub/curl" <<EOF
#!/bin/sh
out=""; url=""
while [ \$# -gt 0 ]; do
  case "\$1" in -o) out="\$2"; shift 2 ;; -*) shift ;; *) url="\$1"; shift ;; esac
done
echo "\$url" >> "$tmp/urls.log"
case "\$url" in
  */releases/latest) body="$tmp/latest.json" ;;
  */releases\?*|*/releases) body="$tmp/releases.json" ;;
  */download/v0.1[0-9].0/orc_0.1[0-9].0_*.tar.gz) body="$tmp/orc.tar.gz" ;;
  */download/v0.1[0-9].0/checksums.txt)
    v=\$(printf '%s' "\$url" | sed -E 's|.*/download/v([^/]+)/.*|\1|')
    for os in darwin linux; do for arch in amd64 arm64; do
      printf '%s  orc_%s_%s_%s.tar.gz\n' "$sum" "\$v" "\$os" "\$arch"
    done; done > "\${out:-/dev/stdout}"
    exit 0 ;;
  *) exit 22 ;;
esac
if [ -n "\$out" ]; then cp "\$body" "\$out"; else cat "\$body"; fi
EOF
chmod +x "$tmp/stub/curl"

# expect_install <case> <want version> [ENV=VALUE...]
expect_install() {
  local name="$1" want="$2"; shift 2
  rm -rf "${tmp:?}/bin" "$tmp/urls.log"; mkdir -p "$tmp/bin"
  if out="$(env "$@" PATH="$tmp/stub:$PATH" ORC_BIN_DIR="$tmp/bin" sh "$repo_root/cli/install.sh" 2>&1)" \
    && grep -qF "Installed orc ${want} to" <<< "$out"; then
    pass=$((pass + 1))
  else
    echo "verify-install: FAIL — $name: want ${want}. Output: $out"; status=1
  fi
}

expect_install "a plugin release is Latest" v0.13.0
expect_install "ORC_VERSION pins the tag" v0.12.0 ORC_VERSION=v0.12.0
if grep -q 'api.github.com' "$tmp/urls.log"; then
  echo "verify-install: FAIL — ORC_VERSION set, but the installer called the API"; status=1
fi

if [ "$status" -eq 0 ]; then echo "verify-install: OK ($pass cases)"; fi
exit "$status"
