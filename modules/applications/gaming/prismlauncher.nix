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

  # Requires an explicit uid on the NixOS user (provided by defaultUser in modules/base/users.nix).
  prismRuntimeDirectory = "/run/user/${
    toString config.users.users.${config.custom.mainUser}.uid
  }/prismlauncher";

  cfgEntry = {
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
lib.mkIf (config.custom.desktop.enable && (isDarwin || config.custom.applications.gaming.enable)) {
  # Installed via Homebrew cask on macOS (modules/applications/homebrew.nix).
  hjem.users.${config.custom.mainUser} = {
    packages = lib.optionals isLinux [
      (pkgs.prismlauncher.override {
        jdks = with pkgs; [
          zulu17
          zulu21
        ];
      })
    ];

    files = lib.optionalAttrs isDarwin {
      "Library/Application Support/PrismLauncher/prismlauncher.cfg" = cfgEntry;
    };

    xdg.data.files = lib.optionalAttrs isLinux {
      "PrismLauncher/prismlauncher.cfg" = cfgEntry;
    };
  };
}
