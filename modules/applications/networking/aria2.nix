{
  config,
  lib,
  pkgs,
  _class,
  ...
}:

let
  homeDir = config.users.users.${config.custom.mainUser}.home;
in
lib.mkIf config.custom.desktop.enable (
  lib.mkMerge [
    {
      hjem.users.${config.custom.mainUser} = {
        packages = [ pkgs.aria2 ];

        xdg.config.files."aria2/aria2.conf" = {
          generator = (pkgs.formats.keyValue { }).generate "aria2.conf";
          value = {
            bt-enable-lpd = true;
            bt-max-open-files = 256;
            bt-max-peers = 0;
            continue = true;
            dir = "${homeDir}/Downloads";
            enable-dht = true;
            enable-dht6 = true;
            enable-rpc = true;
            file-allocation = "falloc";
            max-concurrent-downloads = 16;
            max-connection-per-server = 16;
            min-split-size = "1M";
            peer-agent = "qBittorrent/4.5.2";
            peer-id-prefix = "-qB4520-";
            rpc-listen-all = true;
            rpc-listen-port = 6800;
            split = 64;
          };
        };
      };
    }

    (lib.optionalAttrs (_class == "nixos") {
      hjem.users.${config.custom.mainUser}.systemd.services.aria2 = {
        description = "Aria2c daemon";
        documentation = [ "man:aria2c(1)" ];
        wantedBy = [ "default.target" ];
        serviceConfig = {
          ExecStart = "${lib.getExe pkgs.aria2} --enable-rpc";
          Restart = "on-failure";
        };
      };
    })

    (lib.optionalAttrs (_class == "darwin") {
      launchd.user.agents.aria2.serviceConfig = {
        ProgramArguments = [
          (lib.getExe pkgs.aria2)
          "--conf-path=${homeDir}/.config/aria2/aria2.conf"
        ];
        KeepAlive = true;
        RunAtLoad = true;
      };
    })
  ]
)
