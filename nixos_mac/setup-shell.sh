#!/bin/bash

# Explicit, one-time setup. Never called by installation or shell startup.
set -euo pipefail

if [[ "$(uname -s)" != Darwin || "$(uname -m)" != arm64 ]]; then
    echo "This configuration requires an Apple Silicon Mac." >&2
    exit 1
fi

if [[ "$(id -u)" == 0 ]]; then
    echo "Run this script as your normal user, not root." >&2
    exit 1
fi

FISH="$HOME/.nix-profile/bin/fish"
if [[ ! -x "$FISH" ]]; then
    echo "Activate the Home Manager configuration before setting up Fish." >&2
    exit 1
fi

if ! grep -Fxq "$FISH" /etc/shells; then
    printf '%s\n' "$FISH" | sudo tee -a /etc/shells >/dev/null
fi

USERNAME="$(id -un)"
CURRENT_SHELL="$(dscl . -read "/Users/$USERNAME" UserShell)"
if [[ "$CURRENT_SHELL" != "UserShell: $FISH" ]]; then
    chsh -s "$FISH"
fi

echo "Fish is registered as your login shell at $FISH."
