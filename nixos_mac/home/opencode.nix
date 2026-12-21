{ ... }:

{
  # Link only the config file, leaving OpenCode-managed plugin dependencies
  # (package.json, node_modules) and service.json unmanaged in ~/.config/opencode.
  xdg.configFile."opencode/opencode.jsonc".source = ./opencode/opencode.jsonc;
}
