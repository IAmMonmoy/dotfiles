{ pkgs
, ...
}:

{
  # Package the prebuilt upstream release because nixpkgs does not provide fx.sh.
  home.packages = [
    (pkgs.callPackage ../pkgs/fx.nix { })
  ];

  # Link only configuration files, leaving fx-managed runtime state (sessions,
  # prompt history, MCP logins, usage cache, skills, and credentials) unmanaged.
  # On macOS, Vercel sign-in and saved API keys live in Keychain.
  home.file.".fx/settings.json".source = ./fx/settings.json;
  home.file.".fx/agents/build/profile.json".source = ./fx/agents/build/profile.json;
  home.file.".fx/agents/plan/profile.json".source = ./fx/agents/plan/profile.json;
  home.file.".fx/agents/plan/prompt.md".source = ./fx/agents/plan/prompt.md;
}
