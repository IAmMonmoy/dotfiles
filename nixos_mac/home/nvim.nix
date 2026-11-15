{ pkgs, ... }:

{
  programs.neovim = {
    enable = true;
    defaultEditor = true;
    package = pkgs.neovim-unwrapped;
    withPython3 = false;
    withRuby = false;

    extraPackages = with pkgs; [
      fd
      clang
      nodejs
      python3
      tree-sitter
    ];

    initLua = ''
      -- Make the Nix-pinned manager available before Neovim loads start packages.
      vim.opt.rtp:prepend("${pkgs.vimPlugins.lazy-nvim}")
      vim.g.mapleader = " "
      vim.g.maplocalleader = "\\"

      local lockfile = vim.fn.stdpath("state") .. "/lazy-lock.json"
      vim.fn.mkdir(vim.fn.stdpath("state"), "p")
      local pinned = vim.fn.readfile("${./lazy-lock.json}")
      vim.fn.writefile(pinned, lockfile)
      local spec = {
        { "LazyVim/LazyVim", import = "lazyvim.plugins" },
        { import = "lazyvim.plugins.extras.lang.java" },
        { import = "lazyvim.plugins.extras.lang.go" },
        { "catppuccin/nvim", name = "catppuccin", priority = 1000 },
        { "LazyVim/LazyVim", opts = { colorscheme = "catppuccin-mocha" } },
      }
      -- Keep plugin commits fixed even if :Lazy update is run accidentally.
      -- The explicit update mode writes a new lockfile for review in this repo.
      if vim.env.NVIM_UPDATE_PLUGINS ~= "1" then
        for name, pin in pairs(vim.json.decode(table.concat(pinned, "\n"))) do
          spec[#spec + 1] = { name, optional = true, commit = pin.commit }
        end
      end

      require("lazy").setup({
        spec = spec,
        -- Lazy needs a writable lockfile; never write into the Nix store.
        lockfile = lockfile,
        checker = { enabled = false },
        change_detection = { notify = false },
        rocks = { enabled = false },
      })
    '';
  };
}
