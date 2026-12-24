{
  lib,
  _class,
  ...
}:

{
  imports = [
    ./documents.nix
    ./gaming.nix
    ./media
    ./networking
    ./packages.nix
  ]
  ++ lib.optionals (_class == "darwin") [
    ./homebrew.nix
  ];
}
