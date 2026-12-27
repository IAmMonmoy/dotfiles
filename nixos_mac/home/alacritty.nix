{ pkgs, ... }:

{
  # Nerd Font glyphs for Neovim/LazyVim icons. Home Manager's macOS fonts module
  # copies fonts from home.packages into ~/Library/Fonts/HomeManager.
  home.packages = [ pkgs.nerd-fonts.jetbrains-mono ];

  programs.alacritty = {
    enable = true;

    settings = {
      font = {
        size = 16.0;
        normal = {
          family = "JetBrainsMono Nerd Font Mono";
          style = "Regular";
        };
      };
      terminal.shell = {
        program = "${pkgs.fish}/bin/fish";
      };
      selection = {
        save_to_clipboard = true;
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
