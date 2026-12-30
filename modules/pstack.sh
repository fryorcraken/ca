# shellcheck shell=bash
# https://github.com/cursor/plugins/tree/main/pstack
mkdir -p "$CLAUDE_HOME/rules"
cp "$CA_DIR/files/pstack-models.md" "$CLAUDE_HOME/rules/pstack-models.md"

claude plugin marketplace add cursor/plugins </dev/null ||
  claude plugin marketplace update cursor-plugins </dev/null
claude plugin install pstack@cursor-plugins --scope user </dev/null
