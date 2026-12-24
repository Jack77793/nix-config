{
  config,
  lib,
  pkgs,
  _class,
  ...
}:

let
  isDarwin = _class == "darwin";
  isLinux = _class == "nixos";
  skills = import ./skills.nix { inherit pkgs; };
  mcpServers = import ./mcp-servers.nix { inherit lib pkgs; };

  skillsDir = if isDarwin then ".gemini/config/skills" else ".gemini/antigravity-cli/skills";

  skillFiles = lib.mapAttrs' (
    name: source:
    lib.nameValuePair "${skillsDir}/${name}" {
      inherit source;
    }
  ) skills;
in
lib.mkIf config.custom.development.agents.enable {
  # Installed via Homebrew cask on macOS (modules/applications/homebrew.nix).
  hjem.users.${config.custom.mainUser} = {
    packages = lib.optionals isLinux [ pkgs.antigravity-cli ];

    files =
      skillFiles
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
  };
}
