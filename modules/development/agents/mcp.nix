{
  config,
  lib,
  pkgs,
  ...
}:

let
  mcpServers = import ./mcp-servers.nix { inherit lib pkgs; };
in
lib.mkIf config.custom.development.agents.enable {
  home-manager.users.${config.custom.mainUser}.xdg.configFile."mcp/mcp.json".source =
    mcpServers.linuxJson;
}
