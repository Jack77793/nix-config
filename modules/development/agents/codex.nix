{
  config,
  lib,
  pkgs,
  ...
}:

let
  tomlFormat = pkgs.formats.toml { };
  skills = import ./skills.nix { inherit pkgs; };
  mcpServers = (import ./mcp-servers.nix { inherit lib pkgs; }).linux;

  skillFiles = lib.mapAttrs' (
    name: source:
    lib.nameValuePair ".codex/skills/${name}" {
      inherit source;
    }
  ) skills;
in
lib.mkIf config.custom.development.agents.enable {
  home-manager.users.${config.custom.mainUser}.home = {
    packages = [ pkgs.codex ];

    file = skillFiles // {
      ".codex/AGENTS.md".source = ./AGENTS.md;
      ".codex/config.toml".source = tomlFormat.generate "codex-config.toml" {
        default_permissions = ":danger-full-access";
        mcp_servers = mcpServers;
        tui = {
          fullscreen_transcript = false;
          status_line = [
            "model-with-reasoning"
            "current-dir"
            "branch-changes"
            "permissions"
            "approval-mode"
            "context-remaining"
            "five-hour-limit"
            "weekly-limit"
            "run-state"
            "codex-version"
          ];
          status_line_use_colors = true;
          theme = "nord";
        };
      };
    };
  };
}
