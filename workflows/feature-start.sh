#!/usr/bin/env bash

# Create a new feature (or bugfix/hotfix/test) branch from a fresh mainline.
#
# Usage:
#   feature-start <TICKET-ID> [category]
#
# Examples:
#   feature-start ID-123            # → feature/ID-123
#   feature-start ID-123 bugfix     # → bugfix/ID-123
#   feature-start ID-123 hotfix     # → hotfix/ID-123

set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/wf-common.sh"

TICKET="${1:-}"
CATEGORY="${2:-feature}"

show_help() {
  cat <<'EOF'
feature-start — Create a new branch from a fresh mainline (main/master).

Usage:
  feature-start <TICKET-ID> [category]

Arguments:
  <TICKET-ID>   Ticket or task identifier (e.g. ID-123, WEB-500)
  [category]    Branch prefix: feature (default), bugfix, hotfix, test

Options:
  -h, --help    Show this help message and exit

Environment:
  WF_DRY_RUN=1  Preview git commands without executing them

Examples:
  feature-start ID-123            # creates feature/ID-123
  feature-start ID-123 bugfix     # creates bugfix/ID-123
  feature-start ID-123 hotfix     # creates hotfix/ID-123
EOF
}

if [[ "$TICKET" == "-h" || "$TICKET" == "--help" ]]; then
  show_help
  exit 0
fi

[[ -z "$TICKET" ]] && wf_die "Usage: feature-start <TICKET-ID> [feature|bugfix|hotfix|test]"

# Validate category
case "$CATEGORY" in
  feature|bugfix|hotfix|test) ;;
  *) wf_die "Invalid category '$CATEGORY'. Use: feature, bugfix, hotfix, or test." ;;
esac

require_git_repo

MAINLINE=$(detect_mainline)
BRANCH="${CATEGORY}/${TICKET}"

wf_header "Starting branch: $BRANCH"

# Stash if dirty
STASHED=false
if ! require_clean_tree 2>/dev/null; then
  wf_info "Stashing uncommitted changes..."
  wf_run "git stash push -m 'wf: auto-stash before feature-start'"
  STASHED=true
fi

wf_run "git checkout $MAINLINE"
wf_run "git pull"
wf_run "git checkout -b $BRANCH"

if [[ "$STASHED" == "true" ]]; then
  wf_info "Restoring stashed changes..."
  wf_run "git stash pop" || wf_warn "Stash pop failed — resolve manually with: git stash pop"
fi

wf_ok "Branch $BRANCH created from $MAINLINE"
