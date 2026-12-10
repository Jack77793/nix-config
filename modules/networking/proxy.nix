{
  config,
  lib,
  pkgs,
  ...
}:

{
  config = lib.mkMerge [
    (lib.mkIf config.custom.hostDefaults.enable {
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

    (lib.mkIf config.services.sing-box.enable (
      let
        singBoxService = config.systemd.services.sing-box.serviceConfig;
      in
      {
        systemd.services.sing-box.environment = {
          RUNTIME_DIRECTORY = "/etc/sing-box";
        };

        preservation.preserveAt."/nix/persist".directories = [
          {
            directory = "/var/lib/${singBoxService.StateDirectory}";
            user = singBoxService.User;
            group = singBoxService.Group;
            mode = singBoxService.StateDirectoryMode;
          }
        ];
      }
    ))

    (lib.mkIf config.services.dae.enable {
      services.dae = {
        configFile = config.age.secrets."config.dae".path;
      };
    })
  ];
}
