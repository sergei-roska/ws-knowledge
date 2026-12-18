#!/usr/bin/env bash

# Merge the latest changes from an explicit source branch into the current feature branch.
#
# Usage:
#   sync-main <SOURCE-BRANCH>
#
# Automatically stashes uncommitted changes if present.

set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/wf-common.sh"

SOURCE_BRANCH="${1:-}"

show_help() {
  cat <<'EOF'
sync-main — Merge the latest changes from an explicit source branch into the current branch.

Automatically stashes uncommitted changes before switching branches and
restores them after the merge completes.

Usage:
  sync-main <SOURCE-BRANCH>

Arguments:
  <SOURCE-BRANCH>  Source branch to merge from (e.g. main, develop, maintanance_update)

Options:
  -h, --help       Show this help message and exit

Environment:
  WF_DRY_RUN=1     Preview git commands without executing them
EOF
}

if [[ "$SOURCE_BRANCH" == "-h" || "$SOURCE_BRANCH" == "--help" ]]; then
  show_help
  exit 0
fi

[[ -z "$SOURCE_BRANCH" ]] && wf_die "Usage: sync-main <SOURCE-BRANCH>"
[[ $# -gt 1 ]] && wf_die "Unknown option: $2"

require_git_repo

FEATURE=$(current_branch)

[[ "$FEATURE" == "$SOURCE_BRANCH" ]] && wf_die "Already on $SOURCE_BRANCH — switch to a feature branch first."

wf_header "Syncing $SOURCE_BRANCH → $FEATURE"

# Stash if dirty
STASHED=false
if ! require_clean_tree 2>/dev/null; then
  wf_info "Stashing uncommitted changes..."
  wf_run "git stash push -m 'wf: auto-stash before sync-main'"
  STASHED=true
fi

wf_run "git checkout $SOURCE_BRANCH"
wf_run "git pull"
wf_run "git checkout $FEATURE"

wf_step "git merge $SOURCE_BRANCH"
if ! git merge "$SOURCE_BRANCH"; then
  wf_err "Merge conflicts detected. Resolve them, then run:"
  wf_info "  git merge --continue"
  [[ "$STASHED" == "true" ]] && wf_info "  git stash pop   # restore stashed changes"
  exit 1
fi

if [[ "$STASHED" == "true" ]]; then
  wf_info "Restoring stashed changes..."
  wf_run "git stash pop" || wf_warn "Stash pop had conflicts — resolve manually."
fi

wf_ok "$SOURCE_BRANCH merged into $FEATURE"
