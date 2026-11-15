{ pkgs
, inputs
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
    ./home/tmux.nix
    ./home/python.nix
    ./home/java.nix
  ];

  home = {
    inherit username homeDirectory stateVersion;
    sessionPath = [ "$HOME/.local/bin" ];

    packages = (import ./home/common_packages.nix { inherit pkgs; }) ++ [
      inputs.herdr.packages.${pkgs.stdenv.hostPlatform.system}.default
    ];
  };

  programs.man.generateCaches = false;
}
