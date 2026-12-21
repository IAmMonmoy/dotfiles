{ pkgs
, username
, homeDirectory
, stateVersion
, ...
}:

{
  imports = [
    ./home/alacritty.nix
    ./home/fish.nix
    ./home/git.nix
    ./home/nvim.nix
    ./home/opencode.nix
    ./home/pi.nix
    ./home/fx.nix
    ./home/tmux.nix
    ./home/python.nix
    ./home/java.nix
  ];

  home = {
    inherit username homeDirectory stateVersion;
    sessionPath = [ "$HOME/.local/bin" ];

    packages = import ./home/common_packages.nix { inherit pkgs; };
  };

  programs.man.generateCaches = false;
}
