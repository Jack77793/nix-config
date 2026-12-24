{ _class, lib, ... }:

{
  imports = [
    ./core.nix
    ./users.nix
    ./hjem.nix
  ]
  ++ lib.optionals (_class == "nixos") [
    ./profiles.nix
  ];
}
