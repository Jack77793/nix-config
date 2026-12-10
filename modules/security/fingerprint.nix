{ config, lib, ... }:

{
  config = lib.mkIf config.services.fprintd.enable {
    preservation.preserveAt."/nix/persist".directories = [
      {
        directory = "/var/lib/fprint";
        mode = "0700";
      }
    ];
  };
}
