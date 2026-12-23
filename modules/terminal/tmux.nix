{
  config,
  lib,
  pkgs,
  _class,
  ...
}:

let
  shell = if _class == "darwin" then pkgs.zsh else config.users.users.${config.custom.mainUser}.shell;
  shellPath = if lib.isDerivation shell then "${shell}${shell.shellPath}" else shell;
in
{
  home-manager.users.${config.custom.mainUser} = {
    home.packages = [ pkgs.tmux ];

    xdg.configFile."tmux/tmux.conf".text = ''
      set  -g default-shell "${shellPath}"
      ${builtins.readFile ./tmux.conf}
    '';
  };
}
