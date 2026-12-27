{
  config,
  lib,
  agenix,
  pkgs,
  _class,
  ...
}:

{
  hjem.users.${config.custom.mainUser}.packages = [
    agenix.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];
}
// lib.optionalAttrs (_class == "nixos") {
  age.identityPaths = lib.mkDefault [ "/nix/persist/etc/ssh/ssh_host_ed25519_key" ];
}
