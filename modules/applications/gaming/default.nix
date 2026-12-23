{
  config,
  lib,
  pkgs,
  _class,
  ...
}:

{
  imports = [
    ./prismlauncher.nix
  ];

  options = lib.optionalAttrs (_class == "nixos") {
    custom.applications.gaming.enable = lib.mkEnableOption "gaming related accessories";
  };

  config = lib.optionalAttrs (_class == "nixos") (
    lib.mkIf config.custom.applications.gaming.enable {
      assertions = [
        {
          assertion = config.custom.desktop.enable;
          message = "Gaming option cannot be enabled without desktop enabled.";
        }
      ];

      home-manager.users.${config.custom.mainUser} = lib.mkMerge [
        # Games & launchers
        {
          home.packages = with pkgs; [
            gnome-mines
            gnome-sudoku
            mindustry-wayland
            osu-lazer-bin
            steam
          ];
        }

        # MangoHud
        {
          home.packages = [ pkgs.mangohud ];
          xdg.configFile."MangoHud/MangoHud.conf".text = ''
            cpu_mhz
            cpu_power
            cpu_stats
            cpu_temp
            font_file=${pkgs.nerd-fonts.iosevka-term}/share/fonts/truetype/NerdFonts/IosevkaTerm/IosevkaTermNerdFont-Bold.ttf
            fps
            frame_timing
            frametime
            gpu_core_clock
            gpu_stats
            gpu_temp
            proc_vram
            procmem
            text_outline
            throttling_status
          '';
        }
      ];

      programs.gamescope.enable = true;
    }
  );
}
