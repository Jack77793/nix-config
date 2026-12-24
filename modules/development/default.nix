{
  config,
  lib,
  pkgs,
  _class,
  ...
}:

let
  homeDir = config.users.users.${config.custom.mainUser}.home;
  pnpmHome = "${homeDir}/.local/share/pnpm";
  isSandboxDev =
    _class == "nixos" && config.custom.development.enable && config.custom.profile == "sandbox";
in
{
  imports = [
    ./agents
    ./git.nix
    ./neovim
    ./python.nix
    ./uv.nix
  ];

  options.custom.development = {
    enable = lib.mkEnableOption "extended development tools";
    python.enable = lib.mkEnableOption "shared Python environment" // {
      default = config.custom.development.enable;
    };
    uv.enable = lib.mkEnableOption "uv Python package manager" // {
      default = config.custom.development.enable;
    };
  };

  config = {
    hjem.users.${config.custom.mainUser} = lib.mkIf isSandboxDev {
      packages = with pkgs; [
        curl
        openssh
        nodejs
        pnpm
        gcc
        cmake
        pkg-config
      ];
      environment.sessionVariables = {
        TERM = "xterm-256color";
        JITI_FS_CACHE = "${homeDir}/.cache/jiti";
        npm_config_cache = "${homeDir}/.cache/npm";
        PNPM_HOME = pnpmHome;
      };
    };

    custom.development.python.extraPackages = lib.mkAfter (
      ps:
      lib.optionals
        (_class == "nixos" && config.custom.development.enable && config.custom.desktop.enable)
        [
          ps.secretstorage
        ]
    );
  }
  // lib.optionalAttrs (_class == "nixos") {
    environment.extraInit = lib.mkIf isSandboxDev ''
      if [ "$HOME" = "${homeDir}" ]; then
        case ":$PATH:" in
          *":${pnpmHome}:"*) ;;
          *) export PATH="${pnpmHome}:$PATH" ;;
        esac
      fi
    '';
  };
}
