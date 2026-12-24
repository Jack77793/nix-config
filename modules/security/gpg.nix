{
  config,
  lib,
  pkgs,
  _class,
  ...
}:

lib.mkIf (_class == "darwin" || config.custom.profile != "sandbox") (
  if _class == "nixos" then
    {
      programs.gnupg.agent = {
        enable = true;
        pinentryPackage =
          if config.custom.desktop.enable then pkgs.pinentry-gnome3 else pkgs.pinentry-curses;
      };
    }
  else
    {
      hjem.users.${config.custom.mainUser} = {
        packages = with pkgs; [
          gnupg
          pinentry_mac
        ];

        files.".gnupg/gpg-agent.conf".text = ''
          grab
          pinentry-program ${lib.getExe pkgs.pinentry_mac}
        '';
      };
    }
)
