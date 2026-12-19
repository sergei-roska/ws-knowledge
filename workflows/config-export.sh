#!/usr/bin/env bash

# Export Drupal configuration and stage config files for commit.
#
# Usage:
#   config-export              # export and git add config/default/
#   config-export --diff       # also show git diff of staged config

set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/wf-common.sh"
require_git_repo

show_help() {
  cat <<'EOF'
config-export — Export Drupal configuration and stage it for commit.

Runs drush cex -y and stages the config directory with git add.

Usage:
  config-export [--diff]

Options:
  --diff        Show git diff of staged configuration changes
  -h, --help    Show this help message and exit

Environment:
  WF_PLATFORM   Override platform detection: ddev | lando | local (auto-detected)
  WF_DRY_RUN=1  Preview commands without executing them
EOF
}

SHOW_DIFF=false
for arg in "$@"; do
  case "$arg" in
    --diff) SHOW_DIFF=true ;;
    -h|--help) show_help; exit 0 ;;
    *) wf_die "Unknown option: $arg" ;;
  esac
done

require_platform_running

wf_header "Config export (${WF_PLATFORM})"

wf_drush "cex -y"

# Detect config directory from drush or fall back to config/default
CONFIG_DIR="config/default"
if [[ -d "config/sync" ]]; then
  CONFIG_DIR="config/sync"
fi

wf_run "git add $CONFIG_DIR/"

if [[ "$SHOW_DIFF" == "true" ]]; then
  wf_info "Staged config changes:"
  git diff --cached --stat -- "$CONFIG_DIR/"
fi

wf_ok "Config exported and staged from $CONFIG_DIR/"
