#!/usr/bin/env bash
# Check the editor defaults pair: .editorconfig and the JSON override map.
set -u

CONFIG="config/editor-defaults.json"
EDITORCONFIG=".editorconfig"
failures=0

usage() {
  printf 'usage: %s [config.json] [.editorconfig]\n' "$0"
}

fail() {
  failures=$((failures + 1))
  printf 'fail %s\n' "$1"
}

pass() {
  printf 'ok   %s\n' "$1"
}

if [ "${1:-}" = "-h" ] || [ "${1:-}" = "--help" ]; then
  usage
  exit 0
fi

if [ "$#" -ge 1 ]; then
  CONFIG="$1"
fi
if [ "$#" -ge 2 ]; then
  EDITORCONFIG="$2"
fi

if [ ! -f "$CONFIG" ]; then
  printf 'missing config: %s\n' "$CONFIG"
  exit 2
fi
if [ ! -f "$EDITORCONFIG" ]; then
  printf 'missing editorconfig: %s\n' "$EDITORCONFIG"
  exit 2
fi

if command -v python3 >/dev/null 2>&1; then
  if python3 -c 'import json,sys; json.load(open(sys.argv[1]))' "$CONFIG" 2>/dev/null; then
    pass "json parses"
  else
    fail "json does not parse"
  fi
else
  pass "json parse skipped"
fi

first=""
while IFS= read -r line; do
  trimmed="${line#"${line%%[![:space:]]*}"}"
  case "$trimmed" in
    ''|\#*|\;*) continue ;;
  esac
  first="$trimmed"
  break
done < "$EDITORCONFIG"

if [ "$first" = "root = true" ]; then
  pass "root marker first"
else
  fail "first directive is not root = true"
fi

dupes=$(grep -E '^\[[^]]+\]$' "$EDITORCONFIG" | sort | uniq -d)
if [ -z "$dupes" ]; then
  pass "no duplicate sections"
else
  fail "duplicate sections found"
fi

if grep -qE $'^\t' "$EDITORCONFIG"; then
  fail "tab indentation in editorconfig"
else
  pass "no tab indentation"
fi

languages=$(grep -oE 'languages\.[a-z0-9_-]+\.' "$CONFIG" | sed -e 's/^languages\.//' -e 's/\.$//' | sort -u)
if [ -z "$languages" ]; then
  fail "no language overrides found"
else
  for lang in $languages; do
    style_needle="languages.$lang.indent_style"
    size_needle="languages.$lang.indent_size"
    if grep -qF "$style_needle" "$CONFIG" && grep -qF "$size_needle" "$CONFIG"; then
      pass "language $lang complete"
    else
      fail "language $lang missing indent_style or indent_size"
    fi
  done
fi

if [ "$failures" -eq 0 ]; then
  printf 'all checks passed\n'
  exit 0
fi

printf '%d check(s) failed\n' "$failures"
exit 1
