{
  config,
  lib,
  pkgs,
  _class,
  ...
}:

let
  mangohudFormat = pkgs.formats.keyValue {
    mkKeyValue = k: v: if v == true then k else "${k}=${toString v}";
  };
in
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

      hjem.users.${config.custom.mainUser} = {
        packages = with pkgs; [
          gnome-mines
          gnome-sudoku
          mangohud
          mindustry-wayland
          osu-lazer-bin
          steam
        ];

        xdg.config.files."MangoHud/MangoHud.conf" = {
          generator = mangohudFormat.generate "MangoHud.conf";
          value = {
            cpu_mhz = true;
            cpu_power = true;
            cpu_stats = true;
            cpu_temp = true;
            font_file = "${pkgs.nerd-fonts.iosevka-term}/share/fonts/truetype/NerdFonts/IosevkaTerm/IosevkaTermNerdFont-Bold.ttf";
            fps = true;
            frame_timing = true;
            frametime = true;
            gpu_core_clock = true;
            gpu_stats = true;
            gpu_temp = true;
            proc_vram = true;
            procmem = true;
            text_outline = true;
            throttling_status = true;
          };
        };
      };

      programs.gamescope.enable = true;
    }
  );
}
