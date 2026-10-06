{ pkgs, lib, ... }:

{
  home.packages = with pkgs; [
    codex
    aider-chat
    goose
  ];

  # OpenHands is distributed as a Python CLI rather than a nixpkgs package.
  home.activation.installOpenHands = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    $DRY_RUN_CMD env \
      PATH=/usr/bin:/bin:$PATH \
      CC=/usr/bin/cc \
      CARGO_TARGET_AARCH64_APPLE_DARWIN_LINKER=/usr/bin/cc \
      ${pkgs.uv}/bin/uv tool install --upgrade openhands --python 3.12
  '';

  home.sessionPath = [ "$HOME/.local/bin" ];
}
