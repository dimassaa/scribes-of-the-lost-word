#!/usr/bin/env bash
# Syntax-check the inline script in index.html. No runtime is added to the app.
set -euo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
tmpdir="$(mktemp -d "${TMPDIR:-/tmp}/perepischiki-check.XXXXXX")"
trap 'rm -rf "$tmpdir"' EXIT
tmp="$tmpdir/check.js"

node - "$root/index.html" "$tmp" <<'NODE'
const fs = require('fs');
const [, , src, out] = process.argv;
const html = fs.readFileSync(src, 'utf8');
const match = html.match(/<script>\r?\n([\s\S]*?)\r?\n<\/script>/);
if (!match) {
  console.error('check: inline <script> not found in index.html');
  process.exit(1);
}
fs.writeFileSync(out, match[1]);
NODE

node --check "$tmp"
echo "OK: inline script parses"
