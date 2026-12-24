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
  hjem.users.${config.custom.mainUser} = {
    packages = [ pkgs.tmux ];

    xdg.config.files."tmux/tmux.conf".text = ''
      set  -g default-shell "${shellPath}"
      ${builtins.readFile ./tmux.conf}
    '';
  };
}
