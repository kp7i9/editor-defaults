#!/usr/bin/env bash
# Exercise the lint and render scripts against the real tree and a broken copy.
set -u

ROOT=$(cd "$(dirname "$0")/.." && pwd)
cd "$ROOT" || exit 2

passed=0
failed=0

assert_contains() {
  case "$1" in
    *"$2"*) return 0 ;;
    *) return 1 ;;
  esac
}

check() {
  label="$1"
  shift
  if "$@"; then
    passed=$((passed + 1))
    printf 'pass %s\n' "$label"
  else
    failed=$((failed + 1))
    printf 'FAIL %s\n' "$label"
  fi
}

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

lint_out=$(./scripts/ec-lint.sh 2>&1)
check "lint passes on repo" assert_contains "$lint_out" "all checks passed"

go_out=$(./scripts/ec-render.sh go)
check "go uses tabs" assert_contains "$go_out" "indent_style = tab"
check "go section header" assert_contains "$go_out" "[*.go]"

py_out=$(./scripts/ec-render.sh py)
check "py indents with four spaces" assert_contains "$py_out" "indent_size = 4"
check "py wrap hint" assert_contains "$py_out" "max_line_length = 100"

md_out=$(./scripts/ec-render.sh md)
check "md keeps trailing whitespace" assert_contains "$md_out" "trim_trailing_whitespace = false"

yml_out=$(./scripts/ec-render.sh yml)
check "yaml indents with two spaces" assert_contains "$yml_out" "indent_size = 2"

./scripts/ec-render.sh nope >/dev/null 2>&1
render_status=$?
check "unknown extension exits 3" [ "$render_status" -eq 3 ]

{
  printf '# copy without root marker\n'
  tail -n +2 .editorconfig
} > "$tmp/.editorconfig"
broken_out=$(./scripts/ec-lint.sh config/editor-defaults.json "$tmp/.editorconfig" 2>&1)
check "lint flags missing root" assert_contains "$broken_out" "first directive is not root = true"

printf '%d passed, %d failed\n' "$passed" "$failed"
if [ "$failed" -eq 0 ]; then
  exit 0
fi
exit 1
