{
  lib,
  _class,
  agenix,
  preservation,
  lanzaboote,
  ...
}:

{
  imports = lib.optionals (_class == "nixos") [
    agenix.nixosModules.default
    preservation.nixosModules.preservation
    lanzaboote.nixosModules.lanzaboote
  ];

  options.custom.hostDefaults.enable =
    lib.mkEnableOption "shared platform and Nix maintenance defaults"
    // {
      default = true;
    };
}
