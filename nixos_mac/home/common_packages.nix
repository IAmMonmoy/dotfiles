{ pkgs }:

with pkgs; [
  # archives
  zip
  unzip
  wget

  # utils
  jq
  eza
  fzf
  curl
  ripgrep
  gnumake
  nixpkgs-fmt
  luajitPackages.fzf-lua

  # productivity
  ansible
  btop
  tmux
  fish
  ghq
  peco
  tree-sitter

  # languages
  clang
  go
  libiconv
  rustc
  rustlings
  cargo
  rustfmt
  clippy
  rust-analyzer
  nodejs

  # IDEs
  zed-editor
  vscode
  jetbrains.pycharm

  # nvim
  luajit
  luarocks
  lazygit

  # cloud
  google-cloud-sdk
]
