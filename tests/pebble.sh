#!/usr/bin/env bash
# Build a small app and use it in the three emulated watches with ca-pebble.
# Usage: tests/pebble.sh [DIRECTORY FOR THE SCREENSHOTS]
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
ca="$here/../bin/ca-pebble"
out="$(realpath "${1:-/tmp}")"
work="$(mktemp -d)"; trap 'rm -rf "$work"' EXIT
cp -r "$here/pebble-app" "$work/app"
cd "$work/app"
pebble build >"$work/build.log" 2>&1 </dev/null || { tail -n 20 "$work/build.log"; exit 1; }
echo "built"

expect() { # WATCH TEXT: the app logs what it shows
  for _ in $(seq 20); do "$ca" "$1" logs | tail -n 1 | grep -qF -- "$2" && return; sleep .5; done
  echo "$1: expected '$2', last log: $("$ca" "$1" logs | tail -n 1)" >&2
  return 1
}
try() { # WATCH
  "$ca" "$1" wipe
  "$ca" "$1" install
  expect "$1" "count 0 | no message | connected"
  "$ca" "$1" shot "$out/ca-pebble-$1-before.png"
  "$ca" "$1" press up 3
  "$ca" "$1" press down
  expect "$1" "count 2 | no message"
  "$ca" "$1" message Text=hello
  expect "$1" "count 2 | hello"
  "$ca" "$1" shot "$out/ca-pebble-$1.png"
  ! cmp -s "$out/ca-pebble-$1-before.png" "$out/ca-pebble-$1.png" || { echo "$1: the screen did not change" >&2; return 1; }
  "$ca" "$1" hold select
  expect "$1" "count 0 | hello"
  "$ca" "$1" stop
  [ "$("$ca" "$1" status)" = stopped ]
  echo "$1: ok"
}
pids=()
for w in emery gabbro flint; do (set -e; try "$w") & pids+=($!); done
rc=0
for p in "${pids[@]}"; do wait "$p" || rc=1; done
[ "$rc" = 0 ] || { echo "FAIL"; exit 1; }
echo "PASS"
