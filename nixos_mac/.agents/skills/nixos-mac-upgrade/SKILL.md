---
name: nixos-mac-upgrade
description: >-
  Upgrade the nixos_mac standalone Home Manager configuration on Apple Silicon
  macOS. Use when the user explicitly asks to upgrade, update, or migrate Nix,
  Home Manager, or nixpkgs, including stable branch and package refreshes.
---

# Upgrade nixos_mac

Run every command from the `nixos_mac/` flake root. Follow `AGENTS.md`, preserve
existing work, and use `nixos-mac-verify` for the shared validation procedure.

## 1. Assess the current state

```bash
git status --short
nix --version
nix store info                         # daemon version
home-manager --version
nix profile list --json                # identify a stale CLI installation
home-manager generations | head -3
launchctl print system/org.nixos.nix-daemon 2>/dev/null | head -20
grep -E 'url = .*github|ref' flake.nix flake.lock
```

Record the current Nix client/daemon versions, Home Manager version and branch,
nixpkgs branch, and recent generation before changing anything.

## 2. Confirm the latest stable releases

Use official sources before selecting branches:

- NixOS releases: <https://nixos.org/blog/announcements/> and
  <https://channels.nixos.org/>. Stable releases ship in May and November;
  nixpkgs uses `nixos-YY.MM` branches.
- Home Manager releases and branches:
  <https://nix-community.github.io/home-manager/release-notes.xhtml> and
  <https://github.com/nix-community/home-manager/branches>. Its
  `release-YY.MM` branch must match nixpkgs; `master` targets the next
  development cycle and mismatched stable branches are unsupported.
- Upstream Nix releases: <https://github.com/NixOS/nix/releases> and
  <https://nix.dev/manual/nix/latest/release-notes/>. Nix has a separate release
  cadence. Staying on the nixpkgs-shipped version is valid unless the user asks
  for an upstream release.

The nixpkgs-shipped Nix fallback path is available at
`https://raw.githubusercontent.com/NixOS/nixpkgs/<branch>/nixos/modules/installer/tools/nix-fallback-paths.nix`.

## 3. Migrate branches and refresh packages

When moving to a new stable release, update `flake.nix` to matching branches:

```nix
nixpkgs.url = "github:NixOS/nixpkgs/nixos-YY.MM";
home-manager.url = "github:nix-community/home-manager/release-YY.MM";
```

Refresh the lock only as requested: targeted for one input, or full for an
explicit all-package upgrade. Review the resulting diff.

```bash
nix flake update nixpkgs --flake path:.
# Or, for an explicitly requested full refresh:
nix flake update --flake path:.
git diff flake.lock
```

Fix breakage in `home/` and `pkgs/`, including dropped packages,
`allowUnfreePredicate` entries, `problems.handlers`, and renamed options. Do not
change `home.stateVersion` as part of the migration.

## 4. Align a stale Home Manager CLI

If `nix profile list --json` shows a channel-installed `home-manager` CLI rather
than the flake package, replace only that profile element:

```bash
nix build path:.#packages.aarch64-darwin.default --no-link --print-out-paths
nix profile remove home-manager
nix profile add /nix/store/<hash>-home-manager
command -v home-manager
home-manager --version
```

Never remove `home-manager-path`; Home Manager activation owns that element.

## 5. Validate and activate

Load `nixos-mac-verify` and complete its formatter, flake check, explicit build
of all four checks, activation, and diff check. Do not activate after a failed
check. After activation, the current generation reported by
`home-manager generations` should correspond to the built `activation` output.

## 6. Upgrade the Nix daemon only when explicitly requested

An upstream Nix upgrade is separate from updating nixpkgs. First inspect the
default target:

```bash
nix upgrade-nix --dry-run
```

To select a specific upstream release instead:

1. Download its Apple Silicon archive and find the store path:

   ```bash
   curl -sSfL https://releases.nixos.org/nix/nix-<ver>/nix-<ver>-aarch64-darwin.tar.xz -o /tmp/nix.tar.xz
   tar -tJf /tmp/nix.tar.xz | grep -oE 'store/[a-z0-9]{32}-nix-<ver>' | sort -u
   ```

2. Confirm the path is cached; expect HTTP `200`:

   ```bash
   curl -s -o /dev/null -w '%{http_code}\n' https://cache.nixos.org/<hash>.narinfo
   ```

3. Write `/tmp/nix-fallback.nix`:

   ```nix
   { aarch64-darwin = "/nix/store/<hash>-nix-<ver>"; }
   ```

4. Dry-run the pinned target:

   ```bash
   nix upgrade-nix --dry-run --nix-store-paths-url file:///tmp/nix-fallback.nix
   ```

5. Upgrade the root-owned profile and restart the daemon:

   ```bash
   sudo /nix/var/nix/profiles/default/bin/nix upgrade-nix \
     --nix-store-paths-url file:///tmp/nix-fallback.nix
   sudo launchctl kickstart -k system/org.nixos.nix-daemon
   ```

   The full Nix path is required because sudo's secure PATH may omit it. The
   kickstart makes launchd pick up the new daemon binary. If sudo cannot prompt,
   use the macOS admin dialog only with the user's consent:

   ```bash
   osascript -e 'do shell script "/nix/var/nix/profiles/default/bin/nix upgrade-nix --nix-store-paths-url file:///tmp/nix-fallback.nix && /bin/launchctl kickstart -k system/org.nixos.nix-daemon" with administrator privileges'
   ```

   Otherwise stop, report the permission blocker, and provide the exact sudo
   commands above.

6. Verify the client, daemon, and running process:

   ```bash
   nix --version
   nix store info
   /nix/var/nix/profiles/default/bin/nix-daemon --version
   ps -axo pid,lstart,command | grep '[n]ix-daemon'
   ```

7. Delete the temporary archive and fallback file, then rerun the checks from
   `nixos-mac-verify`.

## 7. Report

Report Nix client/daemon and Home Manager versions before and after, branch and
lock changes, checks and activation results, untested items, and blockers.
