{ pkgs
, ...
}: {
  # Configure Fish shell
  programs.fish = {
    enable = true;

    shellInit = ''
      # Ensure Nix and Home Manager packages are available in every Fish shell.
      for profile_bin in \
        $HOME/.nix-profile/bin \
        $HOME/.local/state/nix/profile/bin \
        /etc/profiles/per-user/$USER/bin \
        /nix/var/nix/profiles/default/bin \
        /run/current-system/sw/bin
        if test -d $profile_bin
          fish_add_path --path --move $profile_bin
        end
      end

      # Let Cargo's linker find libiconv when using Nix-provided clang on macOS.
      set -gx LIBRARY_PATH ${pkgs.libiconv}/lib $LIBRARY_PATH
      set -gx CPATH ${pkgs.libiconv}/include $CPATH

      # OpenCode's Tavily and Exa web search providers read TAVILY_API_KEY
      # and EXA_API_KEY. Reuse the existing *_SEARCH_KEY secrets without
      # storing another copy (Pi reads the *_SEARCH_KEY names directly).
      if set -q TAVILY_SEARCH_KEY; and not set -q TAVILY_API_KEY
        set -gx TAVILY_API_KEY $TAVILY_SEARCH_KEY
      end
      if set -q EXA_SEARCH_KEY; and not set -q EXA_API_KEY
        set -gx EXA_API_KEY $EXA_SEARCH_KEY
      end
    '';

    interactiveShellInit = ''
      set fish_greeting
    '';

    shellAliases = {
      ll = "ls -la";
      ".." = "cd ..";
      "..." = "cd ../..";
      v = "nvim";
      zed = "zeditor";
    };

    functions = {
      fish_user_key_bindings = ''
        bind \cr peco_select_history
        bind \cf peco_change_directory
      '';

      fish_prompt = ''
        set_color blue
        echo -n (prompt_pwd)
        set_color normal
        echo -n ' > '
      '';

      _peco_change_directory = ''
        set -l peco_flags --layout=bottom-up
        if test (count $argv) -gt 0
          set -a peco_flags --query (string join ' ' -- $argv)
        end
        set -l directory
        ${pkgs.peco}/bin/peco $peco_flags | read -l directory

        if test -n "$directory"
          builtin cd -- "$directory"
          commandline -r ""
          commandline -f repaint
        else
          commandline ""
        end
      '';

      peco_change_directory = ''
        begin
          echo $HOME/.config
          ${pkgs.ghq}/bin/ghq list -p
          ${pkgs.findutils}/bin/find . -maxdepth 1 -type d -not -name '.*' -exec echo {}/ \;
        end | ${pkgs.gnused}/bin/sed -e 's/\/$//' | ${pkgs.gawk}/bin/awk '!a[$0]++' | _peco_change_directory $argv
      '';

      peco_select_history = ''
        if test (count $argv) = 0
          set peco_flags --layout=bottom-up
        else
          set peco_flags --layout=bottom-up --query "$argv"
        end

        history | ${pkgs.peco}/bin/peco $peco_flags | read foo

        if [ $foo ]
          commandline $foo
        else
          commandline ""
        end
      '';
    };

    # Properly formatted plugins section
    plugins = [
      {
        name = "z";
        src = pkgs.fetchFromGitHub {
          owner = "jethrokuan";
          repo = "z";
          rev = "85f863f20f24faf675827fb00f3a4e15c7838d76";
          sha256 = "sha256-+FUBM7CodtZrYKqU542fQD+ZDGrd2438trKM0tIESs0=";
        };
      }
    ];
  };

  # Keep zsh available as a fallback without replacing it during startup.
  programs.zsh = {
    enable = true;
  };
}
