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
    (if _class == "nixos" then agenix.nixosModules.default else agenix.darwinModules.default)
  ]
  ++ lib.optionals (_class == "nixos") [
    ./profiles.nix
    preservation.nixosModules.preservation
    lanzaboote.nixosModules.lanzaboote
  ];
}
