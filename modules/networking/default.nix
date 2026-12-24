{ config, lib, ... }:

let
  isHost = config.custom.profile != "sandbox";
  useNetworkd = isHost && config.custom.networking.manager == "networkd";
in
{
  imports = [
    ./proxy.nix
    ./smartdns.nix
  ];

  options.custom.networking = {
    manager = lib.mkOption {
      type = lib.types.enum [
        "nm"
        "networkd"
      ];
      default = "nm";
      description = "The network backend to use. when set to networkd, systemd-networkd network unit(s) must be configured per host";
    };
  };

  config = lib.mkMerge [
    {
      assertions = [
        {
          assertion = !useNetworkd || config.systemd.network.networks != { };
          message = ''custom.networking.manager = "networkd" requires at least one systemd.network.networks unit.'';
        }
      ];

      services.openssh.enable = lib.mkDefault isHost;
    }

    (lib.mkIf isHost {
      services = {
        resolved.enable = true;

        avahi = {
          enable = true;
          nssmdns4 = true;
          settings.publish = {
            publish-domain = true;
            disable-publishing = false;
            disable-user-service-publishing = false;
            publish-addresses = true;
          };
        };
      };

      networking = {
        timeServers = [
          "ntp.ntsc.ac.cn"
          "ntp.aliyun.com"
        ];
        nftables.enable = true;
        firewall = {
          enable = true;
          allowedTCPPorts = [
            9000
            53317 # localsend
          ];
          allowedUDPPorts = [
            53317 # localsend
          ];
        };
      };
    })

    (lib.mkIf (isHost && config.custom.networking.manager == "nm") {
      networking = {
        networkmanager = {
          enable = true;
          wifi.backend = "iwd";
        };

        wireless.iwd.settings = {
          General.AddressRandomization = "network";
          Network.NameResolvingService = "systemd";
          Settings.AutoConnect = true;
        };
      };

      preservation.preserveAt."/nix/persist".directories = [
        {
          directory = "/var/lib/iwd";
          mode = "0700";
        }
        {
          directory = "/etc/NetworkManager/system-connections";
          mode = "0700";
        }
      ];
    })

    (lib.mkIf useNetworkd {
      networking.useNetworkd = true;
      systemd.network.enable = true;
    })

    (lib.mkIf config.services.openssh.enable {
      services.openssh = {
        openFirewall = true;
        ports = lib.mkDefault [ 484 ];
        settings = {
          PasswordAuthentication = false;
          KbdInteractiveAuthentication = lib.mkDefault false;
          PermitRootLogin = "no";
        };
      };

      environment.enableAllTerminfo = true;
    })

    (lib.mkIf config.services.tailscale.enable {
      services.tailscale.openFirewall = true;

      networking.firewall.trustedInterfaces = [ config.services.tailscale.interfaceName ];

      systemd.services.tailscaled.serviceConfig.Environment = [
        "TS_DEBUG_FIREWALL_MODE=nftables"
      ];

      preservation.preserveAt."/nix/persist".directories = [
        {
          directory = "/var/lib/tailscale";
          mode = "0700";
        }
      ];
    })
  ];
}
