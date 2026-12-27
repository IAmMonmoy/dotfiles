# Agent instructions

## Scope and safety

- These instructions apply to `nixos_mac/` and its scoped CI workflow.
- Target Apple Silicon macOS (`aarch64-darwin`) only. This is standalone Home
  Manager, not nix-darwin; `configuration.nix` is an unused reference example.
- Run commands from `nixos_mac/`. Use `path:.` for flake references so untracked
  files remain visible. Never stage files merely to make Nix evaluation succeed.
- Inspect the working tree before editing. Preserve existing staged, unstaged,
  and untracked work. Do not stage or commit changes unless asked.
- Never increase `home.stateVersion` as a routine package upgrade.
- Neovim uses the user-approved LazyVim starter with runtime-managed plugins.
  Keep plugin updates manual; do not add another plugin manager or automatic
  plugin upgrades without an explicit request.
- Keep installation, shell startup, and activation free of automatic package
  upgrades and unexpected privileged system changes.
- Do not change the login shell, edit `/etc/shells`, or run `setup-shell.sh`
  unless the user explicitly asks.
- If macOS blocks app updates or activation, stop and report the permission
  requirement. Prefer a local graphical terminal with App Management access.
  Never bypass permissions or Gatekeeper, or enable Full Disk Access over SSH.

## Skills and validation

- Use `nixos-mac-verify` after configuration, dependency, or script changes. It
  owns the formatting, check, build, and activation procedure. Activate only
  after all checks pass, and smoke-test affected runtime behavior when practical.
- For documentation-only changes, review the diff and command accuracy; a full
  configuration rebuild is not required.
- Use `nixos-mac-upgrade` only when the user explicitly asks to upgrade, update,
  or migrate Nix, Home Manager, or nixpkgs. It owns release research, branch
  migration, CLI alignment, and the optional upstream Nix daemon procedure.

## Dependency review and reporting

- After every change, review related packages, flake inputs, and CI actions.
  Recommend relevant upgrades, or explicitly state that none are needed.
- Keep dependencies pinned in `flake.lock`; never refresh it merely because a
  file changed. Prefer targeted updates such as
  `nix flake update nixpkgs --flake path:.`, and reserve
  `nix flake update --flake path:.` for an explicitly requested full refresh.
- Report what passed, what was not tested, and any blockers. Evaluation alone
  does not prove a successful build or activation. For upgrades, also report
  versions before and after and the next refresh recommendation.
