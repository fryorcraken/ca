#!/usr/bin/env bash
# Set up a Claude Code cloud environment.
#
#   setup.sh [logos] [android] [pebble] [no-pstack]
#
# Runs as root on Ubuntu 24.04, before Claude Code starts. Modules run in
# parallel under one deadline, because a setup longer than about five minutes
# is not cached. A failed module is reported and recorded for the agent, but
# does not fail the script: a non-zero exit can stop the session from starting.
set -uo pipefail

CA_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
export CA_DIR
# shellcheck source=lib/common.sh
. "$CA_DIR/lib/common.sh"

usage() { echo "usage: setup.sh [logos] [android] [pebble] [no-pstack]" >&2; }

profiles=() pstack=1
for arg in "$@"; do
  case "$arg" in
    logos | android | pebble) profiles+=("$arg") ;;
    no-pstack) pstack=0 ;;
    *) echo "setup.sh: unknown option '$arg'" >&2; usage; exit 2 ;;
  esac
done
has() { [[ " ${profiles[*]-} " == *" $1 "* ]]; }

[ "$(id -u)" = 0 ] || { echo "setup.sh: must run as root" >&2; exit 2; }
mkdir -p "$CA_STATE" "$CA_BIN" "$CLAUDE_HOME/skills"
rm -f "$CA_STATE"/*.log "$CA_STATE"/*.status
rm -f /tmp/ca-session-start.ran /tmp/ca-basecamp-build.log # not from an earlier session
printf '%s\n' "${profiles[@]-}" >"$CA_STATE/profiles"

# Everything else needs the packages from base.
run_module base

if [ "$pstack" = 1 ]; then run_module pstack & fi
if has logos; then
  { run_module rust && run_module scaffold; } &
  { run_module nix && run_module logos; } &
fi
if has android; then run_module android & fi
if has pebble; then run_module pebble & fi
wait

write_settings
write_claude_md
summary
exit 0
