{ config, lib, ... }:

lib.mkIf config.custom.hostDefaults.enable {
  networking = {
    nftables.enable = true;
    firewall = {
      enable = true;
      allowedTCPPorts = [
        9000
        53317 # localsend
      ];
      # allowedTCPPortRanges = [];
      allowedUDPPorts = [
        53317 # localsend
      ];
      # allowedUDPPortRanges = [];
    };
  };
}
