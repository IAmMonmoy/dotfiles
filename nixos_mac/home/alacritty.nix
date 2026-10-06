{ pkgs
, inputs
, ...
}:

let
  herdr = inputs.herdr.packages.${pkgs.stdenv.hostPlatform.system}.default;
in
{
  programs.alacritty = {
    enable = true;

    settings = {
      font.size = 16.0;
      terminal.shell = {
        program = "${pkgs.fish}/bin/fish";
      };
    };
  };

  xdg.configFile."herdr/config.toml".text = ''
    onboarding = false

    [terminal]
    default_shell = "${pkgs.fish}/bin/fish"
    shell_mode = "non_login"
  '';
}
