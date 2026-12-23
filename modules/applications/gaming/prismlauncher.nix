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
  iniFormat = pkgs.formats.ini { };

  # Requires an explicit uid on the NixOS user (provided by defaultUser in modules/base/users.nix).
  prismRuntimeDirectory = "/run/user/${
    toString config.users.users.${config.custom.mainUser}.uid
  }/prismlauncher";

  settings = {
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

  cfgFile = iniFormat.generate "prismlauncher.cfg" {
    General = settings;
  };
in
lib.mkIf (isDarwin || (isLinux && config.custom.applications.gaming.enable)) {
  # Installed via Homebrew cask on macOS (modules/applications/homebrew.nix).
  home-manager.users.${config.custom.mainUser} = {
    home = {
      packages = lib.optionals isLinux [
        (pkgs.prismlauncher.override {
          jdks = with pkgs; [
            zulu17
            zulu21
          ];
        })
      ];
      file = lib.optionalAttrs isDarwin {
        "Library/Application Support/PrismLauncher/prismlauncher.cfg".source = cfgFile;
      };
    };

    xdg.dataFile = lib.optionalAttrs isLinux {
      "PrismLauncher/prismlauncher.cfg".source = cfgFile;
    };
  };
}
