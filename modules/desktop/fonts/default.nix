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
      fonts.packages = with pkgs; [
        corefonts
        iosevka
        nerd-fonts.iosevka-term
        (noto-fonts.overrideAttrs (old: {
          postPatch = (old.postPatch or "") + ''
            rm -rf fonts/*/unhinted/variable-ttf
          '';
        }))
        noto-fonts-cjk-sans-static
        noto-fonts-cjk-serif-static
        noto-fonts-color-emoji
        sarasa-gothic
        vista-fonts
        vista-fonts-chs
        vista-fonts-cht
      ];
    }

    (lib.optionalAttrs (_class == "nixos") {
      fonts = {
        packages = with pkgs; [
          arphic-ukai
          lmodern
          source-han-sans
          source-han-serif
        ];
        enableDefaultPackages = false;
        fontDir.enable = true;
        fontconfig = {
          enable = true;
          defaultFonts = {
            emoji = [ "Noto Color Emoji" ];
            monospace = [
              "Sarasa Fixed SC"
              "Sarasa Fixed TC"
              "Sarasa Fixed J"
              "Sarasa Fixed K"
              "IosevkaTerm Nerd Font"
            ];
            sansSerif = [
              "Sarasa Fixed SC"
              "Sarasa Fixed TC"
              "Sarasa Fixed J"
              "Sarasa Fixed K"
              "Noto Sans"
            ];
            serif = [
              "Noto Serif CJK SC"
              "Noto Serif CJK TC"
              "Noto Serif CJK JP"
              "Noto Serif CJK KR"
              "Noto Serif"
            ];
          };
        };
      };

      hjem.users.${config.custom.mainUser}.xdg.config.files = {
        "fontconfig/conf.d/80-mappings.conf".source = ./config/mappings.conf;
        "fontconfig/conf.d/75-steam.conf" = lib.mkIf config.custom.applications.gaming.enable {
          source = ./config/steam.conf;
        };
      };
    })

    (lib.optionalAttrs (_class == "darwin") {
      system.activationScripts.fonts.text = lib.mkAfter ''
        ${pkgs.coreutils}/bin/touch -c "/Library/Fonts/Nix Fonts"
      '';
    })
  ]
)
