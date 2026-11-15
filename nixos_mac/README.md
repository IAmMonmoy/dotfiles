# Apple Silicon macOS dotfiles

Standalone Home Manager configuration for **Apple Silicon Macs only**
(`aarch64-darwin`). This is not a nix-darwin system configuration.

## Install

1. Install [Nix](https://nixos.org/download/#nix-install-macos), then reopen your
   terminal.
2. Clone this repository and enter `dotfiles/nixos_mac`.
3. Set `username` in `flake.nix` if it differs from `rajobraihan`.
   `homeDirectory` is derived from it. Keep `stateVersion` unchanged for existing
   installations unless following Home Manager migration instructions.
4. Run:

   ```bash
   bash install.sh
   ```

The installer works from any working directory, rejects Intel/Rosetta and
username mismatches, builds the locked activation package, then activates exactly
that build. It does not install Nix, rewrite `nix.conf`, or change your login shell.

To use flake commands outside the installer, enable `nix-command flakes` in your
Nix configuration, or pass `--extra-experimental-features "nix-command flakes"`.

### Optional: make Fish the login shell

After activation:

```bash
bash setup-shell.sh
```

This explicitly registers `$HOME/.nix-profile/bin/fish` in `/etc/shells` and runs
`chsh` if needed. It may request your password. The profile path remains stable
across package upgrades. Neither shell startup nor `nix develop` changes system
settings. Alacritty and tmux launch Fish directly; zsh remains available as a
fallback.

## Validate and apply changes

Run from `nixos_mac`:

```bash
nix fmt
nix flake check --no-build --no-write-lock-file
nix build --no-link --no-write-lock-file \
  .#checks.aarch64-darwin.formatting \
  .#checks.aarch64-darwin.shellcheck \
  .#checks.aarch64-darwin.scripts
nix build .#homeConfigurations.rajobraihan.activationPackage --dry-run
home-manager switch --flake .#rajobraihan
```

Substitute your configured username where necessary. `bash install.sh` can also
be used for subsequent builds and activations; a separate Home Manager CLI
installation is not required.

`nix flake check` without `--no-build` also builds the complete activation
package, including IDEs and development tools, which can be large. The
repository's `nixos_mac` CI workflow evaluates that package and builds the
formatting, ShellCheck, and mocked installer/setup tests on an Apple Silicon
macOS runner. Tests never activate the real configuration or modify system files.

New imported files must be tracked by Git before evaluating the Git-backed
flake:

```bash
git add <new-file>
```

To evaluate untracked local files without staging them, use `path:.` instead of
`.` as the flake reference, for example `nix flake check path:. --no-build`.

### Update packages

```bash
nix flake update
# Or update a single input:
nix flake update nixpkgs
```

Review `flake.lock`, validate, and activate. `nix develop` opens the development
shell without changing the login shell or `/etc/shells`.

### Update Neovim plugins

The `lazy.nvim` manager is pinned through `flake.lock`; LazyVim and its plugins
are pinned in `home/lazy-lock.json`. Startup seeds a writable state lockfile from
the tracked pins, and normal `:Lazy update` keeps those commits fixed.
First use still downloads plugins, and Mason/Tree-sitter may download external
tools or parsers; those are not fully managed by Nix.

After migrating an existing Neovim installation, run `:Lazy restore` once to
align already-installed plugins with the tracked commits.

To intentionally refresh the plugin pins after activating this configuration:

```bash
NVIM_UPDATE_PLUGINS=1 nvim
```

Run `:Lazy update`, wait for completion, then copy the state lockfile **before
opening another normal Neovim session**:

```bash
cp "${XDG_STATE_HOME:-$HOME/.local/state}/nvim/lazy-lock.json" home/lazy-lock.json
```

Review the diff, validate, and reactivate. The update mode is only for explicitly
changing pins; it does not update the Nix-provided plugin manager.

### Roll back

```bash
home-manager generations
home-manager switch --rollback
```

To activate a specific generation, run the `activate` script under the generation
path shown by `home-manager generations`:

```bash
/nix/store/<generation-path>/activate
```

Downloaded Neovim tooling is outside Home Manager generations and is not rolled
back by these commands.

## Files

- `flake.nix`: Apple Silicon platform, identity, inputs, checks, formatter, dev shell.
- `home.nix`: module imports and shared Home Manager settings.
- `home/common_packages.nix`: general tools, language toolchains, IDEs, and `uv`.
- `home/`: Fish, Git, Neovim, Alacritty, tmux, Java, and Python settings.
- `home/lazy-lock.json`: reviewed Neovim plugin commits.
- `configuration.nix`: **unused reference example** for a possible future
  nix-darwin configuration; editing it has no effect on this flake.
- `install.sh`: explicit build and activation.
- `setup-shell.sh`: optional, one-time login-shell setup.

## Store maintenance

Use `nix-collect-garbage` to remove unreferenced store paths and `nix-store
--optimise` to deduplicate store contents. Deleting old generations removes
rollback options; do so only after verifying the current configuration.
