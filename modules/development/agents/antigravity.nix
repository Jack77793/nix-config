{
  lib,
  pkgs,
  _class,
  mkSkillFiles,
  mcpServers,
}:

let
  isDarwin = _class == "darwin";
  isLinux = _class == "nixos";
  skillsDir = if isDarwin then ".gemini/config/skills" else ".gemini/antigravity-cli/skills";
in
{
  # Installed via Homebrew cask on macOS (modules/applications/homebrew.nix).
  packages = lib.optionals isLinux [ pkgs.antigravity-cli ];

  files =
    mkSkillFiles skillsDir
    // {
      ".gemini/config/mcp_config.json".source =
        if isDarwin then mcpServers.darwinJson else mcpServers.linuxJson;
    }
    // lib.optionalAttrs isLinux {
      ".gemini/GEMINI.md".source = ./AGENTS.md;
      ".gemini/antigravity-cli/settings.json" = {
        type = "copy";
        permissions = "600";
        generator = (pkgs.formats.json { }).generate "antigravity-cli-settings.json";
        value = {
          copyOnSelect = false;
          permissions.deny = [ "command(rm -rf)" ];
          showFeedbackSurvey = false;
          toolPermission = "always-proceed";
        };
      };
    };
}
