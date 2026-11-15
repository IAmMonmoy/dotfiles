# UNUSED EXAMPLE: this module is not imported by flake.nix.
# This setup uses standalone Home Manager, not nix-darwin. Keep this file only
# as a reference for a future system-level nix-darwin configuration.
#
# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).

# This configuration is designed for macOS using nix-darwin.
# For more information, see: https://github.com/LnL7/nix-darwin

{ pkgs, ... }:

{

  nixpkgs.config.allowUnfree = true;
  environment.systemPackages = with pkgs; [
    git
    vim
    wget
    curl
  ];

  environment.variables.EDITOR = "vim";
}
