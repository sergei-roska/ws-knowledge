#!/usr/bin/env bash

# Import a database dump and run the full Drupal rebuild cycle.
#
# Usage:
#   db-reset                           # uses default dump file
#   db-reset path/to/dump.sql.gz       # use specific dump file
#
# Default dump: database.sql.gz (in project root)

set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/wf-common.sh"

show_help() {
  cat <<'EOF'
db-reset — Import a database dump and run the full Drupal rebuild cycle.

Imports the dump, then runs drush updb -y, drush cim -y, and drush cr.

Usage:
  db-reset [path/to/dump.sql.gz]

Arguments:
  [path/to/dump.sql.gz]  Path to SQL dump (default: database.sql.gz in project root)

Options:
  -h, --help             Show this help message and exit

Environment:
  WF_DRY_RUN=1           Preview commands without executing them
EOF
}

DEFAULT_DUMP="database.sql.gz"
if [[ "${1:-}" == "-h" || "${1:-}" == "--help" ]]; then
  show_help
  exit 0
fi

require_lando_running

DUMP="${1:-$DEFAULT_DUMP}"

[[ ! -f "$DUMP" ]] && wf_die "Dump file not found: $DUMP"

wf_header "Database reset from $DUMP"

wf_run "lando db-import $DUMP"
wf_run "lando drush updb -y"
wf_run "lando drush cim -y"
wf_run "lando drush cr"

wf_ok "Database reset complete"
