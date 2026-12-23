{
  config,
  lib,
  pkgs,
  _class,
  ...
}:

lib.mkIf ((config.custom.profile or null) != "sandbox") (
  lib.mkMerge [
    (lib.optionalAttrs (_class == "nixos") {
      programs.gnupg.agent = {
        enable = true;
        pinentryPackage =
          if config.custom.desktop.enable then pkgs.pinentry-gnome3 else pkgs.pinentry-curses;
      };
    })
    (lib.optionalAttrs (_class == "darwin") {
      home-manager.users.${config.custom.mainUser}.home = {
        packages = with pkgs; [
          gnupg
          pinentry_mac
        ];

        file.".gnupg/gpg-agent.conf".text = ''
          grab
          pinentry-program ${lib.getExe pkgs.pinentry_mac}
        '';
      };
    })
  ]
)
