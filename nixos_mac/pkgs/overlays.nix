# nixpkgs overlays applied to the pkgs import in flake.nix.
# This flake targets aarch64-darwin only.
_final: prev: {
  # Microsoft's darwin release zip ships Contents/Resources/app/
  # node-compile-cache/** as mode 0600, and the nixpkgs darwin installPhase
  # is a plain `cp -r`, so those root-owned unreadable modes land in the
  # store. Home Manager's targets.darwin.copyApps activation step then
  # rsyncs the app bundle into ~/Applications as the normal user and fails
  # with "Permission denied" on those files, leaving the copied bundle
  # incomplete. Fix the modes at build time so the bundle is fully readable
  # before it enters the store. `chmod -R` does not follow symlinks (BSD
  # default is -P), so store links inside the bundle are left untouched.
  vscode = prev.vscode.overrideAttrs (old: {
    postInstall = (old.postInstall or "") + ''
      chmod -R a+rX "$out/Applications"
    '';
  });
}
