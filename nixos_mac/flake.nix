{
  description = "Home Manager configuration for rajobraihan";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    herdr.url = "github:ogulcancelik/herdr";
  };

  outputs = { self, nixpkgs, home-manager, ... } @ inputs:
    let
      system = "aarch64-darwin";
      username = "rajobraihan";
      homeDirectory = "/Users/${username}";
      stateVersion = "26.05";

      pkgs = import nixpkgs {
        inherit system;
        config = {
          allowUnfree = true;
          problems.handlers = {
            jetbrains-jdk.broken = "warn";
          };
        };
      };

      commonPackages = import ./home/common_packages.nix { inherit pkgs; };
      source = lib.cleanSource ./.;
      lib = nixpkgs.lib;
      shellScripts = [ "install.sh" "setup-shell.sh" ];

    in
    {
      homeConfigurations.${username} = home-manager.lib.homeManagerConfiguration {
        inherit pkgs;
        extraSpecialArgs = {
          inherit inputs username homeDirectory stateVersion;
        };

        # Specify the path to your home configuration here
        modules = [
          ./home.nix
        ];
      };

      packages.${system}.default = home-manager.packages.${system}.default;
      formatter.${system} = pkgs.writeShellApplication {
        name = "format-nixos-mac";
        runtimeInputs = [ pkgs.nixpkgs-fmt ];
        text = ''
          if [ "$#" -eq 0 ]; then
            set -- .
          fi
          exec nixpkgs-fmt "$@"
        '';
      };

      checks.${system} = {
        activation = self.homeConfigurations.${username}.activationPackage;
        formatting = pkgs.runCommand "nixos-mac-formatting"
          {
            nativeBuildInputs = [ pkgs.nixpkgs-fmt ];
          } ''
          nixpkgs-fmt --check ${source}/*.nix ${source}/home/*.nix
          touch "$out"
        '';
        shellcheck = pkgs.runCommand "nixos-mac-shellcheck"
          {
            nativeBuildInputs = [ pkgs.shellcheck ];
          } ''
          shellcheck ${lib.concatMapStringsSep " " (script: "${source}/${script}") shellScripts}
          touch "$out"
        '';
        scripts = pkgs.runCommand "nixos-mac-script-tests"
          {
            nativeBuildInputs = [ pkgs.bash pkgs.python3 ];
          } ''
          python3 ${source}/tests/test_scripts.py
          touch "$out"
        '';
      };

      # For `nix run`
      apps.${system}.default = {
        type = "app";
        program = "${self.homeConfigurations.${username}.activationPackage}/activate";
        meta.description = "Activate the macOS Home Manager configuration";
      };

      # For development environment
      devShells.${system}.default = pkgs.mkShell {
        packages = lib.unique (commonPackages ++ (with pkgs; [
          git
          findutils
          gnused
          coreutils
          nixd
          shellcheck
        ]));
      };
    };
}
