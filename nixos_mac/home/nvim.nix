{ pkgs, ... }:

{
  programs.neovim = {
    enable = true;
    defaultEditor = true;
    package = pkgs.neovim-unwrapped;
    withPython3 = false;
    withRuby = false;
    # Tools LazyVim, Tree-sitter, Telescope, and Mason rely on at runtime.
    extraPackages = with pkgs; [
      clang
      curl
      fd
      git
      ripgrep
      tree-sitter
    ];
    # Home Manager generates nvim/init.lua from initLua (plus the provider
    # stubs from withPython3/withRuby), so the LazyVim bootstrap lives here.
    initLua = ''
      -- bootstrap LazyVim; see lua/config/lazy.lua
      require("config.lazy")
    '';
  };

  # Linked file-by-file (not as a whole directory) so that ~/.config/nvim
  # stays a real directory and lazy.nvim can write lazy-lock.json into it.
  xdg.configFile = {
    "nvim/lua/config/lazy.lua".source = ./nvim/lua/config/lazy.lua;
    "nvim/lua/config/options.lua".source = ./nvim/lua/config/options.lua;
    "nvim/lua/config/keymaps.lua".source = ./nvim/lua/config/keymaps.lua;
    "nvim/lua/config/autocmds.lua".source = ./nvim/lua/config/autocmds.lua;
    "nvim/lua/plugins/example.lua".source = ./nvim/lua/plugins/example.lua;
    "nvim/stylua.toml".source = ./nvim/stylua.toml;
  };
}
