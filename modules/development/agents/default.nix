{
  config,
  lib,
  pkgs,
  _class,
  ...
}:

let
  mcpServers = import ./mcp-servers.nix { inherit lib pkgs; };
in
{
  imports = [
    ./antigravity.nix
  ]
  ++ lib.optionals (_class == "nixos") [
    ./codex.nix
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

    hjem.users.${config.custom.mainUser} =
      lib.mkIf (config.custom.development.agents.enable && _class == "nixos")
        {
          packages = [ pkgs.bubblewrap ];
          xdg.config.files."mcp/mcp.json".source = mcpServers.linuxJson;
        };
  };
}
