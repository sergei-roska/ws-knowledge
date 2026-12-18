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

for arg in "$@"; do
  case "$arg" in
    --cr)      DO_COMPOSER=false; DO_UPDB=false; DO_CIM=false ;;
    --no-updb) DO_UPDB=false ;;
    --no-cim)  DO_CIM=false ;;
    --no-composer) DO_COMPOSER=false ;;
    -h|--help) echo "Usage: drupal-deploy [--cr|--no-composer|--no-updb|--no-cim]"; exit 0 ;;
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
