{
  description = "Home Manager configuration for rajobraihan";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, home-manager }:
    let
      system = "aarch64-darwin";
      username = "rajobraihan";
      homeDirectory = "/Users/${username}";
      stateVersion = "26.05";

      lib = nixpkgs.lib;

      pkgs = import nixpkgs {
        inherit system;
        overlays = [ (import ./pkgs/overlays.nix) ];
        config = {
          allowUnfreePredicate = pkg:
            builtins.elem (lib.getName pkg) [
              "pycharm"
              "vscode"
            ];
          problems.handlers = {
            jetbrains-jdk.broken = "warn";
          };
        };
      };

      commonPackages = import ./home/common_packages.nix { inherit pkgs; };
      source = lib.cleanSource ./.;
      shellScripts = [ "install.sh" "setup-shell.sh" ];

    in
    {
      homeConfigurations.${username} = home-manager.lib.homeManagerConfiguration {
        inherit pkgs;
        extraSpecialArgs = {
          inherit username homeDirectory stateVersion;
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
          nixpkgs-fmt --check ${source}/*.nix ${source}/home/*.nix ${source}/pkgs/*.nix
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
