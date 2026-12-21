---
name: nixos-mac-verify
description: >-
  Validate, build, activate, and verify changes to the nixos_mac standalone Home
  Manager configuration on Apple Silicon macOS, end to end. Use after every
  change to this flake or its home modules.
---

# nixos_mac: run, install, and verify

## Scope and platform

- Apple Silicon macOS (`aarch64-darwin`) only. This is **standalone Home
  Manager**, not nix-darwin. `configuration.nix` is an unused reference example.
- Run every command from the `nixos_mac/` directory (the flake root).
- Neovim intentionally uses the user-approved LazyVim starter with
  runtime-managed plugins. Keep update checks manual and do not add another
  plugin manager or automatic plugin upgrades without an explicit request.
- Never increase `home.stateVersion` as part of a routine upgrade.
- Keep installation, shell startup, and activation free of automatic package
  upgrades and unexpected privileged system changes.

## Flake reference rules

- New untracked files are invisible to the Git-backed `.` flake. Evaluate with
  `path:.` instead, and do **not** stage files merely to make evaluation succeed:

  ```bash
  nix flake check path:. --no-write-lock-file --print-build-logs
  ```

- Use `--locked` for ordinary builds and checks once files are tracked; omit it
  only when intentionally updating `flake.lock`.
- `nix develop` opens the dev shell without changing the login shell or
  `/etc/shells`.

## Verify after every change

After any configuration, dependency, or script change, run the full end-to-end
verification, activating only after the checks pass:

```bash
nix run path:.#formatter.aarch64-darwin -- .
nix flake check path:. --no-write-lock-file --print-build-logs
home-manager switch --flake path:.#rajobraihan
git diff --check
```

What the full check covers (`flake.nix` checks):

- `activation`: builds the complete `homeConfigurations.rajobraihan` activation
  package. It is large (includes IDEs and dev tools) but nothing is activated.
- `formatting`: `nixpkgs-fmt --check` over `*.nix` at the root and in `home/`.
- `shellcheck`: ShellCheck over `install.sh` and `setup-shell.sh`.
- `scripts`: `tests/test_scripts.py`, mocked installer/setup tests.

`home-manager switch` then activates the checked configuration, completing the
end-to-end verification. If formatting or flake checks fail, do not activate.

Additional verification guidance:

- Smoke-test affected runtime behavior when practical, especially LazyVim
  startup after touching `home/nvim.nix`. Use isolated temporary XDG directories
  for bootstrap checks so the user's real Neovim state is not modified.
- For documentation-only changes, review the diff and command accuracy; a full
  configuration rebuild is not required.
- Report what passed, what was not tested, and any blockers. Evaluation alone
  does not prove a successful build or activation.

## Update and upgrade review

After every change, review whether related packages, flake inputs, or CI
actions should be updated, and state an upgrade recommendation (or that none is
needed) in the final response. Do not silently refresh dependencies or rewrite
lockfiles just because a file changed.

When an update is requested:

```bash
# Targeted single-input update (preferred when only nixpkgs needs moving)
nix flake update nixpkgs --flake path:.

# Explicit full dependency refresh
nix flake update --flake path:.
```

Then review the `flake.lock` diff and run the full end-to-end verification above,
including activation, only after the checks pass.

## Home Manager activation

Activation runs end to end as the final verification step after the formatting
and flake checks pass:

```bash
home-manager switch --flake path:.#rajobraihan
```

Use the standalone installer or the flake's default app only when explicitly
requested:

```bash
# Option 1: explicit build + activation (also works for later rebuilds)
bash install.sh

# Option 2: the flake's default app runs the activation package
nix run path:.# --extra-experimental-features "nix-command flakes"
```

- `install.sh` works from any directory: it rejects Intel/Rosetta and username
  mismatches, builds the locked activation package, then activates exactly that
  build. It does not install Nix, rewrite `nix.conf`, or change the login shell.
- Activation requires `nix-command flakes` experimental features unless enabled
  in `nix.conf` (`--extra-experimental-features "nix-command flakes"`).

## Login shell (separate, explicit user action)

Do not automatically change the login shell, edit `/etc/shells`, or run
`setup-shell.sh`. Only when the user explicitly asks:

```bash
bash setup-shell.sh
```

It registers `$HOME/.nix-profile/bin/fish` in `/etc/shells` and runs `chsh` if
needed; it may request a password. The profile path stays stable across
package upgrades.

## Permissions and blockers

- If macOS blocks app updates or activation, stop and report the permission
  requirement. Prefer activation from a local graphical terminal with App
  Management access.
- Never bypass permission checks, Gatekeeper, or enable Full Disk Access over SSH.
- Alacritty and Zed are built by Nix and are only ad-hoc signed; do not work
  around Gatekeeper rejection automatically.

## Rollback

```bash
home-manager generations
home-manager switch --rollback
# or activate a specific generation explicitly:
/nix/store/<generation-path>/activate
```

Unmanaged Neovim state (e.g. `~/.local/share/nvim`) is outside Home Manager
generations and is not rolled back.

## Git hygiene

- Preserve existing staged, unstaged, and untracked work.
- Do not stage or commit changes unless asked.
- Inspect the working tree before editing.