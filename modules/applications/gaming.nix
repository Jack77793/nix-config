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

  mangohudFormat = pkgs.formats.keyValue {
    mkKeyValue = k: v: if v == true then k else "${k}=${toString v}";
  };

  # Requires an explicit uid on the NixOS user (provided by defaultUser in modules/base/users.nix).
  prismRuntimeDirectory = "/run/user/${
    toString config.users.users.${config.custom.mainUser}.uid
  }/prismlauncher";

  prismConfig = {
    type = "copy";
    permissions = "644";
    generator = (pkgs.formats.ini { }).generate "prismlauncher.cfg";
    value.General = {
      ApplicationTheme = "system";
      AutoCloseConsole = true;
      AutomaticJavaDownload = false;
      AutomaticJavaSwitch = true;
      CloseAfterLaunch = false;
      ConsoleFont = "sans-serif";
      ConsoleFontSize = 13;
      EnableFeralGamemode = false;
      IconTheme = "flat";
      IgnoreJavaWizard = true;
      Language = "zh";
      ShowConsole = true;
      TheCat = false;
    }
    // lib.optionalAttrs isLinux {
      EnableMangoHud = true;
      JvmArgs = "-Djava.io.tmpdir=${prismRuntimeDirectory}";
      PreLaunchCommand = "mkdir -p ${prismRuntimeDirectory}";
      UseNativeGLFW = true;
      UseNativeOpenAL = true;
    }
    // lib.optionalAttrs isDarwin {
      EnableMangoHud = false;
      JavaPath = "${pkgs.zulu}/bin/java";
      UseNativeGLFW = false;
      UseNativeOpenAL = false;
    };
  };
in
{
  options = lib.optionalAttrs isLinux {
    custom.applications.gaming.enable = lib.mkEnableOption "gaming related accessories";
  };

  config = lib.mkMerge [
    (lib.optionalAttrs isLinux (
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
            (prismlauncher.override {
              jdks = with pkgs; [
                zulu17
                zulu21
              ];
            })
            steam
          ];

          xdg = {
            config.files."MangoHud/MangoHud.conf" = {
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

            data.files."PrismLauncher/prismlauncher.cfg" = prismConfig;
          };
        };

        programs.gamescope.enable = true;
      }
    ))

    # Installed via Homebrew cask on macOS (modules/applications/homebrew.nix).
    (lib.optionalAttrs isDarwin (
      lib.mkIf config.custom.desktop.enable {
        hjem.users.${config.custom.mainUser}.files."Library/Application Support/PrismLauncher/prismlauncher.cfg" =
          prismConfig;
      }
    ))
  ];
}
