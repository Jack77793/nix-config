{
  config,
  lib,
  pkgs,
  osConfig,
  ...
}:

let
  # Requires an explicit uid on the NixOS user (provided by defaultUser in modules/base/users.nix).
  prismRuntimeDirectory = "/run/user/${
    toString osConfig.users.users.${config.home.username}.uid
  }/prismlauncher";
in
{
  programs.prismlauncher = lib.mkMerge [
    {
      enable = true;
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
      };
    }
    (lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
      package = pkgs.prismlauncher.override {
        jdks = with pkgs; [
          zulu17
          zulu21
        ];
      };
      settings = {
        EnableMangoHud = true;
        JvmArgs = "-Djava.io.tmpdir=${prismRuntimeDirectory}";
        PreLaunchCommand = "mkdir -p ${prismRuntimeDirectory}";
        UseNativeGLFW = true;
        UseNativeOpenAL = true;
      };
    })
    (lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
      settings = {
        EnableMangoHud = false;
        JavaPath = "${pkgs.zulu}/bin/java";
        UseNativeGLFW = false;
        UseNativeOpenAL = false;
      };
      # Installed via Homebrew cask on macOS (modules/applications/homebrew.nix).
      package = null;
    })
  ];
}
