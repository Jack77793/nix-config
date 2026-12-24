{
  config,
  lib,
  pkgs,
  _class,
  ...
}:

let
  mcpServers = import ./mcp-servers.nix { inherit lib pkgs; };
  skills = {
    humanizer = "${pkgs.humanizer}/humanizer";
    humanizer-zh = "${pkgs.humanizer-zh}/humanizer-zh";
    doc-coauthoring = "${pkgs.anthropics-skills}/doc-coauthoring";
    docx = "${pkgs.anthropics-skills}/docx";
    pdf = "${pkgs.anthropics-skills}/pdf";
    pptx = "${pkgs.anthropics-skills}/pptx";
    xlsx = "${pkgs.anthropics-skills}/xlsx";
  };
  mkSkillFiles =
    dir: lib.mapAttrs' (name: source: lib.nameValuePair "${dir}/${name}" { inherit source; }) skills;
  skillPaths = builtins.attrValues skills;
in
{
  options.custom.development.agents.enable = lib.mkEnableOption "AI coding agents";

  config = {
    assertions = [
      {
        assertion = !config.custom.development.agents.enable || config.custom.development.enable;
        message = "custom.development.agents.enable requires custom.development.enable.";
      }
    ];

    hjem.users.${config.custom.mainUser} = lib.mkIf config.custom.development.agents.enable (
      lib.mkMerge (
        [
          (import ./antigravity.nix {
            inherit
              lib
              pkgs
              _class
              mkSkillFiles
              mcpServers
              ;
          })
        ]
        ++ lib.optionals (_class == "nixos") [
          {
            packages = [ pkgs.bubblewrap ];
            xdg.config.files."mcp/mcp.json".source = mcpServers.linuxJson;
          }
          (import ./codex.nix {
            inherit
              pkgs
              mkSkillFiles
              mcpServers
              ;
          })
          (import ./pi.nix {
            inherit
              config
              lib
              pkgs
              skillPaths
              mcpServers
              ;
          })
        ]
      )
    );
  };
}
