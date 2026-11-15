#!/bin/bash

set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

if [[ "$(uname -s)" != Darwin || "$(uname -m)" != arm64 ]]; then
    echo "This configuration requires an Apple Silicon Mac (run without Rosetta)." >&2
    exit 1
fi

if [[ "$(id -u)" == 0 ]]; then
    echo "Run this script as your normal user, not root." >&2
    exit 1
fi

if ! command -v nix >/dev/null 2>&1; then
    echo "Install Nix first: https://nixos.org/download/#nix-install-macos" >&2
    exit 1
fi

# Enable flakes for these commands without rewriting the user's nix.conf.
NIX=(nix --extra-experimental-features "nix-command flakes")
USERNAME="$(id -un)"
CONFIGURED_USERNAME="$("${NIX[@]}" eval --raw --no-write-lock-file \
    .#homeConfigurations --apply 'configs: builtins.head (builtins.attrNames configs)')"

if [[ "$USERNAME" != "$CONFIGURED_USERNAME" ]]; then
    echo "Configured user is '$CONFIGURED_USERNAME', but you are '$USERNAME'." >&2
    echo "Update username in $SCRIPT_DIR/flake.nix before installing." >&2
    exit 1
fi

echo "Building Home Manager configuration for $USERNAME..."
ACTIVATION_PACKAGE="$("${NIX[@]}" build --no-link --print-out-paths --no-write-lock-file \
    ".#homeConfigurations.${USERNAME}.activationPackage")"

echo "Activating the configuration..."
"$ACTIVATION_PACKAGE/activate"

echo "Installation complete. Open a new terminal to load the environment."
echo "Optional: run 'bash $SCRIPT_DIR/setup-shell.sh' to make Fish your login shell."
