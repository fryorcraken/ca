# shellcheck shell=bash
# Shared by setup.sh and the modules.

CA_STATE="${CA_STATE:-/var/lib/ca}"           # logs and status of the last run
CA_BIN="${CA_BIN:-/usr/local/bin}"            # on PATH in every shell
CLAUDE_HOME="${CLAUDE_HOME:-$HOME/.claude}"
CA_DEADLINE="${CA_DEADLINE:-280}"             # seconds for the whole setup
CA_START="${CA_START:-$(date +%s)}"
export CA_STATE CA_BIN CLAUDE_HOME CA_DEADLINE CA_START

log() { echo "[$(($(date +%s) - CA_START))s] $*"; }

# Seconds left before the deadline, at least 1.
remaining() {
  local left=$((CA_START + CA_DEADLINE - $(date +%s)))
  echo $((left > 1 ? left : 1))
}

# Run modules/NAME.sh in its own shell with the time that is left.
run_module() {
  local name="$1" t0 rc
  t0="$(date +%s)"
  log "$name: start"
  # shellcheck disable=SC2016  # expanded by the inner bash
  timeout --kill-after=5 "$(remaining)" \
    bash -euo pipefail -c '. "$CA_DIR/lib/common.sh"; . "$CA_DIR/modules/$1.sh"' _ "$name" \
    >"$CA_STATE/$name.log" 2>&1
  rc=$?
  case "$rc" in
    0) echo ok ;;
    124 | 137) echo "timed out" ;;
    *) echo "failed ($rc)" ;;
  esac >"$CA_STATE/$name.status"
  log "$name: $(cat "$CA_STATE/$name.status") in $(($(date +%s) - t0))s"
  [ "$rc" = 0 ] || tail -n 15 "$CA_STATE/$name.log" | sed "s/^/  $name| /"
  return "$rc"
}

fetch() { # URL FILE
  curl -fsSL --retry 3 --connect-timeout 10 --max-time 200 -o "$2" "$1"
}

link_bin() { ln -sfn "$CA_DIR/bin/$1" "$CA_BIN/$1"; }

install_skill() {
  rm -rf "${CLAUDE_HOME:?}/skills/$1"
  cp -r "$CA_DIR/skills/$1" "$CLAUDE_HOME/skills/$1"
}

# Environment variables for the session. Not hooks: a cloud session only runs
# those of its repository or organization.
write_settings() {
  local file="$CLAUDE_HOME/settings.json" env='{}'
  [ -s "$file" ] || echo '{}' >"$file"
  # module-builder's `nix run .` and `.#ui-tests` use LOGOS_BASECAMP_DEV instead
  # of resolving github:logos-co/logos-basecamp, which the cloud refuses.
  ! grep -qx logos "$CA_STATE/profiles" ||
    env="$(jq '.LOGOS_BASECAMP_DEV = "/opt/basecamp-dev/bin/logos-basecamp-dev"
      | .LOGOS_QT_MCP = "/opt/logos-qt-mcp"' <<<"$env")"
  [ ! -d /opt/android-sdk ] ||
    env="$(jq '.ANDROID_HOME = "/opt/android-sdk" | .ANDROID_SDK_ROOT = .ANDROID_HOME' <<<"$env")"
  jq --argjson env "$env" '.env += $env' "$file" >"$file.tmp" && mv "$file.tmp" "$file"
}

# User instructions for the session. Only the block between the markers is ours.
write_claude_md() {
  local file="$CLAUDE_HOME/CLAUDE.md" begin='<!-- BEGIN ca -->' end='<!-- END ca -->' s pstack
  touch "$file"
  sed -i "/^$begin\$/,/^$end\$/d" "$file"
  {
    echo "$begin"
    while read -r s; do [ -z "$s" ] || { cat "$CA_DIR/files/$s.md"; echo; }; done <"$CA_STATE/profiles"
    for s in "$CA_STATE"/*.status; do
      grep -qx ok "$s" && continue
      s="$(basename "$s" .status)"
      echo "- Environment setup: the \`$s\` module $(cat "$CA_STATE/$s.status"). Log: \`$CA_STATE/$s.log\`. Run \`ca-doctor\` to see what is missing."
    done
    pstack="$(find "$CLAUDE_HOME/plugins/cache/cursor-plugins/pstack" -path '*/skills/poteto-mode/SKILL.md' 2>/dev/null | sort -V | tail -n1 || true)"
    if [ -n "$pstack" ]; then
      pstack="${pstack%/skills/*}"
      # shellcheck disable=SC2016  # Markdown
      printf '## pstack\n\n- When the user asks for a pstack skill, such as "poteto mode", and it is not among your skills, read `%s/skills/<name>/SKILL.md` and follow it. If it calls for an agent type you do not have, give a general-purpose agent the instructions in `%s/agents/<name>.md`.\n\n' "$pstack" "$pstack"
    fi
    # Imported, so /pstack:setup-pstack can still rewrite the rules file.
    [ ! -f "$CLAUDE_HOME/rules/pstack-models.md" ] || echo "@$CLAUDE_HOME/rules/pstack-models.md"
    echo "$end"
  } >>"$file"
}

summary() {
  local s total
  total=$(($(date +%s) - CA_START))
  echo "--- setup finished in ${total}s"
  for s in "$CA_STATE"/*.status; do echo "  $(basename "$s" .status): $(cat "$s")"; done
  [ "$total" -lt 300 ] || echo "WARNING: over 5 minutes, this environment may not be cached"
}
