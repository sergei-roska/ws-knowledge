#!/usr/bin/env bash

# Run the Drupal post-deploy cycle: database updates, config import, cache rebuild.
#
# Usage:
#   drupal-deploy          # full cycle: composer + updb + cim + cr
#   drupal-deploy --cr     # cache rebuild only
#   drupal-deploy --no-updb  # skip database updates
#   drupal-deploy --no-composer # skip composer install

set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/wf-common.sh"

DO_COMPOSER=true
DO_UPDB=true
DO_CIM=true
DO_CR=true

show_help() {
  cat <<'EOF'
drupal-deploy — Run the Drupal post-deploy cycle.

Executes: composer install -> drush updb -y -> drush cim -y -> drush cr.

Usage:
  drupal-deploy [options]

Options:
  --cr            Cache rebuild only (skips composer, updb, cim)
  --no-composer   Skip composer install
  --no-updb       Skip database updates (drush updb -y)
  --no-cim        Skip configuration import (drush cim -y)
  -h, --help      Show this help message and exit

Environment:
  WF_PLATFORM     Override platform detection: ddev | lando | local (auto-detected)
  WF_DRY_RUN=1    Preview commands without executing them
EOF
}

for arg in "$@"; do
  case "$arg" in
    --cr)      DO_COMPOSER=false; DO_UPDB=false; DO_CIM=false ;;
    --no-updb) DO_UPDB=false ;;
    --no-cim)  DO_CIM=false ;;
    --no-composer) DO_COMPOSER=false ;;
    -h|--help) show_help; exit 0 ;;
    *) wf_die "Unknown option: $arg" ;;
  esac
done

require_platform_running

wf_header "Drupal deploy cycle (${WF_PLATFORM})"

[[ "$DO_COMPOSER" == "true" ]] && wf_composer "install"
[[ "$DO_UPDB" == "true" ]] && wf_drush "updb -y"
[[ "$DO_CIM" == "true" ]]  && wf_drush "cim -y"
[[ "$DO_CR" == "true" ]]   && wf_drush "cr"

wf_ok "Deploy cycle complete"
