{ ... }:

{
  # Link only configuration files, leaving Pi-managed runtime state
  # (auth.json, models-store.json, sessions, npm/git packages) unmanaged.
  home.file.".pi/agent/settings.json".source = ./pi/settings.json;
  home.file.".pi/agent/models.json".source = ./pi/models.json;
  home.file.".pi/agent/web-search.json".source = ./pi/web-search.json;
  home.file.".pi/agent/keybindings.json".source = ./pi/keybindings.json;
  home.file.".pi/agent/pi-plan-mode.json".source = ./pi/pi-plan-mode.json;
}
