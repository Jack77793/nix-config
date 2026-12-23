{
  config,
  lib,
  pkgs,
  _class,
  ...
}:

{
  imports = [
    ./antigravity.nix
  ]
  ++ lib.optionals (_class == "nixos") [
    ./codex.nix
    ./mcp.nix
    ./pi.nix
  ];

  options.custom.development.agents.enable = lib.mkEnableOption "AI coding agents";

  config = {
    assertions = [
      {
        assertion = !config.custom.development.agents.enable || config.custom.development.enable;
        message = "custom.development.agents.enable requires custom.development.enable.";
      }
    ];

    home-manager.users.${config.custom.mainUser}.home.packages =
      lib.optionals (config.custom.development.agents.enable && _class == "nixos")
        [
          pkgs.bubblewrap
        ];
  };
}
