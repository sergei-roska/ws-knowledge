#!/usr/bin/env bash

# Create a new feature (or bugfix/hotfix/test) branch from an explicit base branch.
#
# Usage:
#   feature-start <TICKET-ID> <BASE-BRANCH> [category]
#
# Examples:
#   feature-start ID-123 main                # → feature/ID-123 from main
#   feature-start ID-123 maintanance_update  # → feature/ID-123 from maintanance_update
#   feature-start ID-123 develop bugfix      # → bugfix/ID-123 from develop

set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/wf-common.sh"

TICKET="${1:-}"
BASE_BRANCH="${2:-}"
CATEGORY="${3:-feature}"

show_help() {
  cat <<'EOF'
feature-start — Create a new branch from an explicit base branch.

Usage:
  feature-start <TICKET-ID> <BASE-BRANCH> [category]

Arguments:
  <TICKET-ID>    Ticket or task identifier (e.g. ID-123, WEB-500)
  <BASE-BRANCH>  Base branch to branch from (e.g. main, develop, maintanance_update)
  [category]     Branch prefix: feature (default), bugfix, hotfix, test

Options:
  -h, --help     Show this help message and exit

Environment:
  WF_DRY_RUN=1   Preview git commands without executing them

Examples:
  feature-start ID-123 main                # creates feature/ID-123 from main
  feature-start ID-123 maintanance_update  # creates feature/ID-123 from maintanance_update
  feature-start ID-123 develop bugfix      # creates bugfix/ID-123 from develop
EOF
}

if [[ "$TICKET" == "-h" || "$TICKET" == "--help" ]]; then
  show_help
  exit 0
fi

[[ -z "$TICKET" || -z "$BASE_BRANCH" ]] && wf_die "Usage: feature-start <TICKET-ID> <BASE-BRANCH> [feature|bugfix|hotfix|test]"

# Validate category
case "$CATEGORY" in
  feature|bugfix|hotfix|test) ;;
  *) wf_die "Invalid category '$CATEGORY'. Use: feature, bugfix, hotfix, or test." ;;
esac

require_git_repo

BRANCH="${CATEGORY}/${TICKET}"

wf_header "Starting branch: $BRANCH (from $BASE_BRANCH)"

# Stash if dirty
STASHED=false
if ! require_clean_tree 2>/dev/null; then
  wf_info "Stashing uncommitted changes..."
  wf_run "git stash push -m 'wf: auto-stash before feature-start'"
  STASHED=true
fi

wf_run "git checkout $BASE_BRANCH"
wf_run "git pull"
wf_run "git checkout -b $BRANCH"

if [[ "$STASHED" == "true" ]]; then
  wf_info "Restoring stashed changes..."
  wf_run "git stash pop" || wf_warn "Stash pop failed — resolve manually with: git stash pop"
fi

wf_ok "Branch $BRANCH created from $BASE_BRANCH"
