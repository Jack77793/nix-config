{
  _class,
  lib,
  agenix,
  preservation,
  lanzaboote,
  ...
}:

{
  imports = [
    ./users.nix
    ./hjem.nix
  ]
  ++ lib.optionals (_class == "nixos") [
    ./profiles.nix
    agenix.nixosModules.default
    preservation.nixosModules.preservation
    lanzaboote.nixosModules.lanzaboote
  ];
}
