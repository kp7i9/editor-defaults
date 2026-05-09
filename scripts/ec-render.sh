#!/usr/bin/env bash
# Resolve one editorconfig section from the flat JSON override map.
set -u

CONFIG="config/editor-defaults.json"
ORDER="indent_style indent_size end_of_line charset trim_trailing_whitespace insert_final_newline max_line_length"

usage() {
  printf 'usage: %s <extension> [config.json]\n' "$0"
  printf 'example: %s go\n' "$0"
}

jget() {
  key="$1"
  grep -m1 -F "$key\":" "$CONFIG" | sed -E 's/^[^:]*:[[:space:]]*"([^"]*)".*$/\1/'
}

resolve() {
  ext="$1"
  prop="$2"
  value=$(jget "languages.$ext.$prop")
  if [ -z "$value" ]; then
    value=$(jget "defaults.$prop")
  fi
  printf '%s' "$value"
}

if [ "$#" -lt 1 ] || [ "${1:-}" = "-h" ] || [ "${1:-}" = "--help" ]; then
  usage
  exit 0
fi

ext="$1"
if [ "$#" -ge 2 ]; then
  CONFIG="$2"
fi

if [ ! -f "$CONFIG" ]; then
  printf 'missing config: %s\n' "$CONFIG"
  exit 2
fi

if ! grep -qF "languages.$ext." "$CONFIG"; then
  printf 'unknown extension: %s\n' "$ext"
  exit 3
fi

printf '[*.%s]\n' "$ext"
for prop in $ORDER; do
  value=$(resolve "$ext" "$prop")
  if [ -n "$value" ]; then
    printf '%s = %s\n' "$prop" "$value"
  fi
done
