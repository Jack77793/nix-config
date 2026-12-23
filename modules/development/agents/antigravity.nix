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
  jsonFormat = pkgs.formats.json { };
  skills = import ./skills.nix { inherit pkgs; };
  mcpServers = import ./mcp-servers.nix { inherit lib pkgs; };

  skillsDir = if isDarwin then ".gemini/config/skills" else ".gemini/antigravity-cli/skills";

  skillFiles = lib.mapAttrs' (
    name: source:
    lib.nameValuePair "${skillsDir}/${name}" {
      inherit source;
    }
  ) skills;

  antigravityMcpServers =
    if isDarwin then
      mcpServers.darwin
    else
      lib.mapAttrs (_: server: server // { type = "stdio"; }) mcpServers.linux;
in
lib.mkIf config.custom.development.agents.enable {
  # Installed via Homebrew cask on macOS (modules/applications/homebrew.nix).
  home-manager.users.${config.custom.mainUser}.home = {
    packages = lib.optionals isLinux [ pkgs.antigravity-cli ];

    file =
      skillFiles
      // {
        ".gemini/config/mcp_config.json".source = jsonFormat.generate "antigravity-mcp-config.json" {
          mcpServers = antigravityMcpServers;
        };
      }
      // lib.optionalAttrs isLinux {
        ".gemini/GEMINI.md".source = ./AGENTS.md;
        ".gemini/antigravity-cli/settings.json".source =
          jsonFormat.generate "antigravity-cli-settings.json"
            {
              copyOnSelect = false;
              permissions.deny = [ "command(rm -rf)" ];
              showFeedbackSurvey = false;
              toolPermission = "always-proceed";
            };
      };
  };
}
