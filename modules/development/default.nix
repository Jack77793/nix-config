{
  config,
  lib,
  pkgs,
  _class,
  ...
}:

let
  homeDir = config.users.users.${config.custom.mainUser}.home;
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

  config = lib.mkMerge [
    (lib.mkIf (config.custom.development.enable && (config.custom.profile or null) == "sandbox") {
      home-manager.users.${config.custom.mainUser}.home = {
        packages = with pkgs; [
          curl
          openssh
          nodejs
          pnpm
          gcc
          cmake
          pkg-config
        ];
        sessionVariables = {
          TERM = "xterm-256color";
          JITI_FS_CACHE = "${homeDir}/.cache/jiti";
          npm_config_cache = "${homeDir}/.cache/npm";
          PNPM_HOME = "${homeDir}/.local/share/pnpm";
        };
        sessionPath = [ "${homeDir}/.local/share/pnpm" ];
      };
    })
    (lib.optionalAttrs (_class == "nixos") {
      custom.development.python.extraPackages = lib.mkAfter (
        ps:
        lib.optionals (config.custom.development.enable && config.custom.desktop.enable) [
          ps.secretstorage
        ]
      );
    })
  ];
}
