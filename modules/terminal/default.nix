{
  lib,
  _class,
  ...
}:

{
  imports = [
    ./ghostty.nix
    ./packages.nix
    ./shell
    ./tmux.nix
    ./tools.nix
  ]
  ++ lib.optional (_class == "nixos") ./locate.nix;

  config = lib.optionalAttrs (_class == "darwin") {
    programs.ssh.extraConfig = ''
      AddKeysToAgent yes
    '';
  };
}
