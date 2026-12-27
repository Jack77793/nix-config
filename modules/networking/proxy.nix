{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.custom.networking.sing-box;
  tunInterface = "sing-tun";
  singBoxService = config.systemd.services.sing-box.serviceConfig;
in
{
  options.custom.networking.sing-box = {
    enable = lib.mkEnableOption "sing-box proxy";
    tun.enable = lib.mkEnableOption "sing-box TUN transparent proxy";
  };

  config = lib.mkMerge [
    {
      assertions = [
        {
          assertion = !cfg.tun.enable || cfg.enable;
          message = "custom.networking.sing-box.tun.enable requires custom.networking.sing-box.enable.";
        }
      ];
    }

    (lib.mkIf (config.custom.profile != "sandbox") {
      programs.proxychains = {
        enable = true;
        package = pkgs.proxychains-ng;
        proxies.sing-box = lib.mapAttrs (_: lib.mkDefault) {
          enable = true;
          type = "socks5";
          host = "127.0.0.1";
          port = 2012;
        };
      };
    })

    (lib.mkIf cfg.enable {
      # Expects a sing-box config secret at /etc/sing-box/config.json in the host's secrets.nix.
      services.sing-box.enable = true;

      preservation.preserveAt."/nix/persist".directories = [
        {
          directory = "/var/lib/${singBoxService.StateDirectory}";
          user = singBoxService.User;
          group = singBoxService.Group;
          mode = singBoxService.StateDirectoryMode;
        }
      ];
    })

    (lib.mkIf (cfg.enable && cfg.tun.enable) {
      networking = {
        firewall.trustedInterfaces = [ tunInterface ];
        networkmanager.unmanaged = lib.mkIf config.networking.networkmanager.enable [
          "interface-name:${tunInterface}"
        ];
      };
    })
  ];
}
