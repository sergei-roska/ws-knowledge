#!/usr/bin/env bash

# Load the free-tier Google API key from the user's GNOME login keyring.
load_google_api_key() {
    local key

    key=$(secret-tool lookup credential google-api-key-free 2>/dev/null) || return 1
    [ -n "$key" ] || return 1

    API_KEY="$key"
}
