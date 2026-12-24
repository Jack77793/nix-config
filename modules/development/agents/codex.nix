{
  config,
  lib,
  pkgs,
  ...
}:

let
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
  hjem.users.${config.custom.mainUser} = {
    packages = [ pkgs.codex ];

    files = skillFiles // {
      ".codex/AGENTS.md".source = ./AGENTS.md;
      ".codex/config.toml" = {
        type = "copy";
        permissions = "600";
        generator = (pkgs.formats.toml { }).generate "codex-config.toml";
        value = {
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
  };
}
