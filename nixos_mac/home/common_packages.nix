{ pkgs }:

with pkgs; [
  # archives
  zip
  unzip
  wget

  # utils
  jq
  gh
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
  uv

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
