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
  loadEnv = config.hjem.users.${config.custom.mainUser}.environment.loadEnv;

  zshrcText = ''
    HISTFILE="${if isDarwin then "$HOME" else "$ZDOTDIR"}/.zsh_history"
    ${lib.optionalString isLinux "alias open='xdg-open'"}
    ${lib.optionalString isLinux ''
      export TMUX_TMPDIR="''${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"
    ''}
    ${lib.optionalString gpgEnabled ''
      export GPG_TTY=$TTY
    ''}

    source ${./config.zsh}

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

  bashrcText = ''
    shopt -q login_shell || . "${loadEnv}"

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

  hjem.users.${config.custom.mainUser} = {
    files = lib.mkMerge [
      (lib.mkIf isZsh (
        {
          ".zshenv".text = ''
            ${lib.optionalString isLinux ''export ZDOTDIR="$HOME/.config/zsh"''}
            . "${loadEnv}"
          '';
        }
        // lib.optionalAttrs isDarwin {
          ".zshrc".text = zshrcText;
        }
      ))

      (lib.mkIf isBash {
        ".profile".text = ''
          . "${loadEnv}"
        '';
        ".bash_profile".text = ''
          [[ -r "$HOME/.profile" ]] && source "$HOME/.profile"
          [[ -r "$HOME/.bashrc" ]] && source "$HOME/.bashrc"
        '';
        ".bashrc".text = bashrcText;
      })
    ];

    xdg.config.files = lib.mkIf (isZsh && isLinux) {
      "zsh/.zshrc".text = zshrcText;
    };
  };
}
