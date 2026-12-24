{
  pkgs,
  mkSkillFiles,
  mcpServers,
}:

{
  packages = [ pkgs.codex ];

  files = mkSkillFiles ".codex/skills" // {
    ".codex/AGENTS.md".source = ./AGENTS.md;
    ".codex/config.toml" = {
      type = "copy";
      permissions = "600";
      generator = (pkgs.formats.toml { }).generate "codex-config.toml";
      value = {
        default_permissions = ":danger-full-access";
        mcp_servers = mcpServers.linux;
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
