{
  config,
  pkgs,
  ...
}:

{
  hjem.users.${config.custom.mainUser} = {
    packages = [ pkgs.tmux ];

    xdg.config.files."tmux/tmux.conf".text = ''
      set  -g default-shell "${config.custom.shellPath}"
      ${builtins.readFile ./tmux.conf}
    '';
  };
}
