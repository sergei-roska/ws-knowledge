#!/usr/bin/env bash

# Load the free-tier Google API key from GOOGLE_API_KEY_FREE.
load_google_api_key() {
    local key="${GOOGLE_API_KEY_FREE:-}"

    [ -n "$key" ] || return 1

    API_KEY="$key"
}
