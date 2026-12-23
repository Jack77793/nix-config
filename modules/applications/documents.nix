{
  config,
  lib,
  pkgs,
  _class,
  ...
}:

lib.mkIf config.custom.desktop.enable (
  lib.mkMerge [
    # TeX Live
    {
      home-manager.users.${config.custom.mainUser}.home.packages = [ pkgs.texliveFull ];
    }

    # Foliate
    (lib.optionalAttrs (_class == "nixos") {
      home-manager.users.${config.custom.mainUser}.home.packages = [ pkgs.foliate ];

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

    # Pandoc + Eisvogel templates
    {
      home-manager.users.${config.custom.mainUser} = {
        home.packages = [ pkgs.pandoc ];
        xdg.dataFile = {
          "pandoc/templates/eisvogel.beamer".source = "${pkgs.eisvogel-template}/share/eisvogel.beamer";
          "pandoc/templates/eisvogel.latex".source = "${pkgs.eisvogel-template}/share/eisvogel.latex";
        };
      };
    }
  ]
)
