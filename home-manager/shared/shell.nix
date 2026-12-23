{
  config,
  pkgs,
  ...
}:

{
  programs.alacritty = {
    enable = true;

    # Palette mirrors ~/.config/wezterm/colors/dank-theme.toml (the current
    # DMS-generated scheme) so switching terminals keeps the same colors.
    # This is intentionally a static Nix copy, not an import of the DMS
    # generated theme file; changing the DMS theme does not recolor Alacritty.
    settings = {
      font = {
        size = 12.0;
        normal.family = "monospace";
      };

      window.padding = {
        x = 8;
        y = 8;
      };

      colors = {
        primary = {
          background = "#131313";
          foreground = "#e2e2e2";
        };
        cursor = {
          text = "#131313";
          cursor = "#ffffff";
        };
        selection = {
          text = "#e2e2e2";
          background = "#d4d4d4";
        };
        normal = {
          black = "#131313";
          red = "#ff7272";
          green = "#9bff7f";
          yellow = "#ffe372";
          blue = "#f2f2f2";
          magenta = "#d4d4d4";
          cyan = "#ffffff";
          white = "#ffefef";
        };
        bright = {
          black = "#484040";
          red = "#ff9f9f";
          green = "#b9ffa5";
          yellow = "#ffeda5";
          blue = "#ffffff";
          magenta = "#ffffff";
          cyan = "#ffffff";
          white = "#fff8f8";
        };
      };

      # Keep the WezTerm defaults that Linux Alacritty can express. Copy/paste
      # (Ctrl+Shift+C/V), scrollback (Shift+PageUp/PageDown) and search
      # (Ctrl+Shift+F) are already Alacritty defaults. Linux Alacritty has no
      # tabs or splits, so Ctrl+Shift+T (new tab) becomes a new window and
      # Ctrl+Shift+W (close tab) becomes Quit.
      keyboard.bindings = [
        {
          key = "N";
          mods = "Control|Shift";
          action = "CreateNewWindow";
        }
        {
          key = "T";
          mods = "Control|Shift";
          action = "CreateNewWindow";
        }
        {
          key = "W";
          mods = "Control|Shift";
          action = "Quit";
        }
        {
          key = "Enter";
          mods = "Alt";
          action = "ToggleFullscreen";
        }
        {
          key = "F11";
          action = "ToggleFullscreen";
        }
        {
          key = "=";
          mods = "Control|Shift";
          action = "IncreaseFontSize";
        }
        {
          key = "+";
          mods = "Control|Shift";
          action = "IncreaseFontSize";
        }
        {
          key = "-";
          mods = "Control|Shift";
          action = "DecreaseFontSize";
        }
        {
          key = "0";
          mods = "Control|Shift";
          action = "ResetFontSize";
        }
        {
          key = "K";
          mods = "Control|Shift";
          action = "ClearHistory";
        }
        {
          key = "X";
          mods = "Control|Shift";
          action = "ToggleViMode";
        }
        {
          key = "M";
          mods = "Control|Shift";
          action = "Hide";
        }
      ];
    };
  };

  programs.fish = {
    enable = true;

    # Keep this list small; abbreviations expand in place and stay visible in
    # history, unlike aliases. `cat` uses bat's plain mode (no headers, no
    # pager) so it behaves like cat when piped or scrolled.
    shellAbbrs = {
      g = "git";
      ga = "git add";
      gc = "git commit";
      gd = "git diff";
      gl = "git log --oneline --graph -12";
      gp = "git push";
      gs = "git status";

      ls = "eza --group-directories-first";
      ll = "eza -lh --git --group-directories-first";
      la = "eza -lah --git --group-directories-first";
      tree = "eza --tree";
      cat = "bat -pp";
    };

    # Do not let Home Manager's starship integration bake the starship store
    # path into fish_prompt: a long-lived shell then breaks after every switch
    # when that store path is GC'd. Invoke starship through the stable HM
    # profile symlink instead, so the generated prompt always resolves to the
    # current generation.
    interactiveShellInit = ''
      if test "$TERM" != dumb
        ${config.home.profileDirectory}/bin/starship init fish | source
      end
    '';
  };

  programs.starship = {
    enable = true;
    enableFishIntegration = false;

    # Named ANSI colors (blue, purple, ...) instead of hex values, so the
    # prompt follows the terminal palette instead of carrying its own theme.
    settings = {
      add_newline = false;
      format = "$directory$git_branch$git_status$nix_shell$cmd_duration$line_break$character";

      character = {
        success_symbol = "[❯](bold green)";
        error_symbol = "[❯](bold red)";
      };

      directory = {
        style = "bold blue";
        format = "[$path]($style) ";
        # Otherwise starship switches to repo-relative rendering inside a git
        # repo and prints "…/.nixos" instead of "~/.nixos".
        truncate_to_repo = false;
        truncation_length = 3;
        truncation_symbol = "…/";
      };

      git_branch = {
        style = "bold purple";
        format = "on [$branch]($style) ";
      };

      git_status = {
        style = "bold red";
        format = "([$all_status$ahead_behind]($style) )";
      };

      # Shows up when direnv has loaded a Nix devshell (IN_NIX_SHELL is set).
      nix_shell = {
        style = "bold cyan";
        symbol = "❄️ ";
        format = "[$symbol$state]($style) ";
      };

      cmd_duration = {
        min_time = 2000;
        style = "bold yellow";
        format = "took [$duration]($style) ";
      };
    };
  };

  programs.fzf = {
    enable = true;
    enableFishIntegration = true;
  };

  programs.zoxide = {
    enable = true;
    enableFishIntegration = true;
  };

  # Keep fzf compact in the terminal instead of taking the whole screen.
  home.sessionVariables.FZF_DEFAULT_OPTS = "--height 40% --layout=reverse --border";

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };

  # Any login shell that is still bash gets rewired to fish. Useful for
  # `bash -l`, `su -`, IDE terminals and anything that ignores the passwd shell.
  # The `$-` check keeps non-interactive `bash -l script.sh` invocations intact.
  home.file.".bash_profile".text = ''
    # Exec fish for interactive sessions only; do not exec in non-interactive shells.
    if [[ $- == *i* ]] \
      && [[ -z "$BASH_EXECUTION_STRING" ]] \
      && [[ $(${pkgs.procps}/bin/ps --no-header --pid=$PPID --format=comm) != "fish" ]]
    then
      shopt -q login_shell && LOGIN_OPTION='--login' || LOGIN_OPTION=""
      exec ${pkgs.fish}/bin/fish $LOGIN_OPTION
    fi
  '';
}
