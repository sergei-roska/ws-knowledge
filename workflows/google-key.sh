#!/usr/bin/env bash

# Load the Google API key from the user's GNOME login keyring.
load_google_api_key() {
    local key

    key=$(secret-tool lookup application ws-knowledge credential google-api-key 2>/dev/null) || return 1
    [ -n "$key" ] || return 1

    API_KEY="$key"
}
