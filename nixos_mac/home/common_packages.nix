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

  # productivity
  ansible
  btop
  ghq
  lazygit
  peco

  # AI tools
  codex
  herdr
  pi-coding-agent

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
  pycharm

  # cloud
  google-cloud-sdk
]
