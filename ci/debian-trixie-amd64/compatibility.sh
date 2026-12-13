#!/usr/bin/env bash
set -euo pipefail
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
printf 'sample-key sample-value\n' > "$work/map.txt"
httxt2dbm -f SDBM -i "$work/map.txt" -o "$work/map"
test -s "$work/map.pag"
test -f "$work/map.dir"
