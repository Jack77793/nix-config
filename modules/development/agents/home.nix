{
  lib,
  pkgs,
  osConfig,
  osClass,
  ...
}:

let
  agentsEnabled = osConfig.custom.development.agents.enable;
  isNixosAgents = agentsEnabled && osClass == "nixos";
in
{
  imports = lib.optionals agentsEnabled (
    [
      ./antigravity.nix
    ]
    ++ lib.optionals (osClass == "nixos") [
      ./codex.nix
      ./mcp.nix
      ./pi.nix
    ]
  );

  home.packages = lib.optionals isNixosAgents [
    pkgs.bubblewrap
  ];
}
