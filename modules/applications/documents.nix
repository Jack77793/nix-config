{
  config,
  lib,
  pkgs,
  _class,
  ...
}:

lib.mkIf config.custom.desktop.enable (
  lib.mkMerge [
    {
      hjem.users.${config.custom.mainUser} = {
        packages = with pkgs; [
          pandoc
          texliveFull
        ];

        xdg.data.files = {
          "pandoc/templates/eisvogel.beamer".source = "${pkgs.eisvogel-template}/share/eisvogel.beamer";
          "pandoc/templates/eisvogel.latex".source = "${pkgs.eisvogel-template}/share/eisvogel.latex";
        };
      };
    }

    (lib.optionalAttrs (_class == "nixos") {
      hjem.users.${config.custom.mainUser}.packages = [ pkgs.foliate ];

      programs.dconf.profiles.user.databases = [
        {
          settings = {
            "com/github/johnfactotum/Foliate/library".view-mode = "list";
            "com/github/johnfactotum/Foliate/viewer/font".minimum-size = lib.gvariant.mkInt32 24;
            "com/github/johnfactotum/Foliate/window".maximized = true;
          };
        }
      ];
    })
  ]
)
