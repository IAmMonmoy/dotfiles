# Agent instructions

## Scope and platform

- These instructions apply to `nixos_mac/` and its scoped CI workflow.
- Target Apple Silicon macOS (`aarch64-darwin`) only.
- This is standalone Home Manager, not nix-darwin. `configuration.nix` is an
  unused reference example.
- Inspect the working tree before editing. Preserve existing staged, unstaged,
  and untracked work. Do not stage or commit changes unless asked.

## Update and upgrade review after every change

- For every change, review whether related packages, flake inputs, or CI actions
  should be updated. Include an upgrade recommendation in the final response, or
  explicitly say that no upgrade is needed for the change.
- If the user requests an update or upgrade, perform it, review the resulting
  diff, and validate before attempting activation.
- Otherwise, suggest relevant upgrades and their commands; do not silently
  refresh dependencies or rewrite lockfiles just because a file changed.
- Prefer targeted input updates when only one dependency needs upgrading:

  ```bash
  nix flake update nixpkgs --flake path:.
  ```

- For an explicitly requested full dependency refresh:

  ```bash
  nix flake update --flake path:.
  ```

- Keep flake dependencies pinned in `flake.lock`. Neovim intentionally uses the
  user-approved LazyVim starter with runtime-managed plugins. Keep plugin update
  checks manual and do not add another plugin manager or automatic plugin
  upgrades without an explicit request.
- Never increase `home.stateVersion` as a routine package upgrade.
- Keep installation, shell startup, and activation free of automatic package
  upgrades and unexpected privileged system changes.

## Validation

Run commands from `nixos_mac/`. Prefer `path:.` when new files are untracked;
Git-backed `.` flakes cannot see those files. Do not stage files merely to make
Nix evaluation succeed.

After configuration, dependency, or script changes:

```bash
nix run path:.#formatter.aarch64-darwin -- .
nix flake check path:. --no-write-lock-file --print-build-logs
home-manager switch --flake path:.#rajobraihan
git diff --check
```

- The full flake check builds the activation package and runs formatting,
  ShellCheck, and mocked installer/setup tests. It does not activate anything.
- `home-manager switch` then activates the checked configuration as the final
  end-to-end verification step. Do not activate if the checks fail.
- Smoke-test affected runtime behavior when practical, especially Neovim startup.
- For documentation-only changes, check the diff and command accuracy; a full
  configuration rebuild is not required.
- Report what passed, what was not tested, and any blockers. Do not claim that
  evaluation alone proves a successful build or activation.

## Activation and permissions

- Build and check changes first, then run Home Manager switch as the final
  end-to-end verification step:

  ```bash
  home-manager switch --flake path:.#rajobraihan
  ```

- Do not activate if the checks fail.

- Do not automatically change the login shell, edit `/etc/shells`, or invoke
  `setup-shell.sh`. Login-shell setup is a separate, explicit user action.
- If macOS blocks app updates, stop and report the permission requirement.
  Prefer activation from a local graphical terminal with App Management access.
  Do not bypass permission checks or enable Full Disk Access over SSH.
