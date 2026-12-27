---
name: nixos-mac-verify
description: >-
  Validate, build, activate, and verify changes to the nixos_mac standalone Home
  Manager configuration on Apple Silicon macOS. Use after configuration,
  dependency, or script changes to this flake or its home modules.
---

# Verify nixos_mac

Run every command from the `nixos_mac/` flake root. These instructions supplement
`AGENTS.md`; preserve existing work and never stage files for Nix evaluation.

## Build and check

Use `path:.` so untracked files are included. For ordinary builds with tracked
files, use `--locked`; omit it only when intentionally updating `flake.lock`.

Run the formatter and flake check:

```bash
nix run path:.#formatter.aarch64-darwin -- .
nix flake check path:. --no-write-lock-file --print-build-logs
```

`nix flake check` may report zero checks without building the derivation checks.
Explicitly build all four:

```bash
nix build path:.#checks.aarch64-darwin.activation \
  path:.#checks.aarch64-darwin.formatting \
  path:.#checks.aarch64-darwin.shellcheck \
  path:.#checks.aarch64-darwin.scripts \
  --no-link --print-out-paths
```

The checks cover:

- `activation`: the complete `homeConfigurations.rajobraihan` activation package;
  building it does not activate anything.
- `formatting`: `nixpkgs-fmt --check` over the Nix sources.
- `shellcheck`: ShellCheck over `install.sh` and `setup-shell.sh`.
- `scripts`: the mocked installer/setup tests in `tests/test_scripts.py`.

## Activate and verify

Only after every check passes:

```bash
home-manager switch --flake path:.#rajobraihan
git diff --check
```

Activation is the final end-to-end check. Afterward, confirm that
`home-manager generations` shows the new generation. Smoke-test affected runtime
behavior when practical, especially LazyVim startup after changing
`home/nvim.nix`; use isolated temporary XDG directories for bootstrap tests so
real Neovim state is untouched.

Activation requires the `nix-command flakes` experimental features unless they
are enabled in `nix.conf`; pass
`--extra-experimental-features "nix-command flakes"` when needed.

## Explicit operational tasks

Use the standalone installer or default app only when requested:

```bash
# Build the locked activation package, then activate exactly that build.
bash install.sh

# Run the flake's activation app.
nix run path:.# --extra-experimental-features "nix-command flakes"
```

`install.sh` works from any directory, rejects unsupported systems and username
mismatches, and does not install Nix, rewrite `nix.conf`, or change the login
shell. `nix develop` likewise does not change the login shell or `/etc/shells`.

Change the login shell only when explicitly requested:

```bash
bash setup-shell.sh
```

This registers `$HOME/.nix-profile/bin/fish` in `/etc/shells` and runs `chsh` if
needed; it may request a password. The profile path is stable across upgrades.

To roll back:

```bash
home-manager generations
home-manager switch --rollback
# Or activate a specific generation:
/nix/store/<generation-path>/activate
```

Unmanaged Neovim state such as `~/.local/share/nvim` is outside Home Manager
generations and is not rolled back.
