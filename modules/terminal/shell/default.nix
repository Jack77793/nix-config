{
  config,
  lib,
  pkgs,
  _class,
  ...
}:

# Derive user shell configuration from the primary user's login shell on NixOS
# (defaulting to zsh on macOS).
let
  isDarwin = _class == "darwin";
  isLinux = _class == "nixos";

  shell = if isDarwin then pkgs.zsh else config.users.users.${config.custom.mainUser}.shell;
  shellPath = if lib.isDerivation shell then "${shell}${shell.shellPath}" else shell;
  shellName = builtins.baseNameOf shellPath;

  isZsh = shellName == "zsh";
  isBash = shellName == "bash";
  gpgEnabled = (config.custom.profile or null) != "sandbox";

  mkSessionVarsSnippet = profileDir: ''
    if [ -r "${profileDir}/etc/profile.d/hm-session-vars.sh" ]; then
      . "${profileDir}/etc/profile.d/hm-session-vars.sh"
    fi
  '';

  zshrcText = ''
    autoload -Uz compinit && compinit

    HISTSIZE=10000
    SAVEHIST=10000
    HISTFILE="${if isDarwin then "$HOME" else "$ZDOTDIR"}/.zsh_history"

    setopt HIST_IGNORE_DUPS
    setopt HIST_IGNORE_SPACE
    setopt NO_NOMATCH
    setopt COMPLETE_ALIASES
    setopt AUTO_CD
    setopt INTERACTIVE_COMMENTS
    setopt LIST_PACKED
    setopt MAGIC_EQUAL_SUBST

    bindkey -e

    alias :q='exit'
    alias eza='eza --icons auto --git'
    alias ls='eza'
    alias ll='eza -lb'
    alias la='eza -lab'
    alias tree='eza -Ta'
    ${lib.optionalString isLinux "alias open='xdg-open'"}

    mkcd() {
      mkdir -p -- "$1" && cd -- "$1"
    }

    try_until_success() {
      local i=1
      while true; do
        echo "Try $i at $(date)."
        "$@" && break
        (( i+=1 ))
        echo
      done
    }

    run_continuously() {
      local i=1
      while true; do
        echo "Run $i at $(date)."
        "$@"
        (( i+=1 ))
        echo
      done
    }

    ${lib.optionalString isLinux ''
      export TMUX_TMPDIR="''${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"
    ''}
    ${lib.optionalString gpgEnabled ''
      export GPG_TTY=$TTY
    ''}

    ${builtins.readFile ./config.zsh}

    if [[ $options[zle] = on ]]; then
      source ${pkgs.fzf}/share/fzf/key-bindings.zsh
      source ${pkgs.fzf}/share/fzf/completion.zsh
    fi

    ${lib.optionalString config.custom.desktop.enable ''
      if [[ -r "$GHOSTTY_RESOURCES_DIR/shell-integration/zsh/ghostty-integration" ]]; then
        source "$GHOSTTY_RESOURCES_DIR/shell-integration/zsh/ghostty-integration"
      fi
    ''}

    source ${pkgs.zsh-autosuggestions}/share/zsh-autosuggestions/zsh-autosuggestions.zsh
    source ${pkgs.zsh-syntax-highlighting}/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
  '';

  mkBashrcText = sessionVarsSnippet: ''
    ${sessionVarsSnippet}

    ${lib.optionalString isLinux ''
      export TMUX_TMPDIR="''${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"
    ''}

    alias eza='eza --icons auto --git'
    alias ls='eza'
    alias ll='eza -lb'
    alias la='eza -lab'
    alias tree='eza -Ta'

    if [[ :$SHELLOPTS: =~ :(vi|emacs): ]]; then
      source ${pkgs.fzf}/share/fzf/key-bindings.bash
      source ${pkgs.fzf}/share/fzf/completion.bash
    fi
  '';
in
{
  programs.zsh.enable = lib.mkDefault isZsh;

  home-manager.users.${config.custom.mainUser} =
    { config, ... }:
    let
      sessionVarsSnippet = mkSessionVarsSnippet config.home.profileDirectory;
    in
    lib.mkMerge [
      (lib.mkIf isZsh {
        home.file = {
          ".zshenv".text = ''
            ${lib.optionalString isLinux ''export ZDOTDIR="$HOME/.config/zsh"''}
            ${sessionVarsSnippet}
          '';
        }
        // lib.optionalAttrs isDarwin {
          ".zshrc".text = zshrcText;
        };

        xdg.configFile = lib.optionalAttrs isLinux {
          "zsh/.zshrc".text = zshrcText;
        };
      })

      (lib.mkIf isBash {
        home.file = {
          ".profile".text = sessionVarsSnippet;
          ".bash_profile".text = ''
            [[ -r "$HOME/.profile" ]] && source "$HOME/.profile"
            [[ -r "$HOME/.bashrc" ]] && source "$HOME/.bashrc"
          '';
          ".bashrc".text = mkBashrcText sessionVarsSnippet;
        };
      })
    ];
}
