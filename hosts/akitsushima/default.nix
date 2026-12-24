{
  config,
  pkgs,
  ...
}:

let
  mkRedroid = name: port: {
    image = "docker.io/redroid/redroid:10.0.0-latest";
    autoStart = true;
    privileged = true;
    ports = [ "127.0.0.1:${toString port}:5555" ];
    volumes = [ "/var/lib/redroid/${name}:/data:rw" ];
    cmd = [
      "androidboot.redroid_width=1280"
      "androidboot.redroid_height=720"
      "androidboot.redroid_dpi=160"
      "androidboot.use_memfd=true"
      "androidboot.redroid_gpu_mode=host"
    ];
  };
in
{
  imports = [
    ./hardware-configuration.nix
    ./secrets.nix
  ];

  custom = {
    profile = "headless";

    development.python.enable = true;
    development.uv.enable = true;
    security.agenix.enable = true;
  };

  system.stateVersion = "26.11";

  boot.lanzaboote.enable = true;

  fonts = {
    fontDir.enable = true;
    packages = with pkgs; [
      noto-fonts-lgc-plus
      noto-fonts-cjk-sans-static
    ];
    fontconfig.defaultFonts.sansSerif = [
      "Noto Sans CJK SC"
      "Noto Sans"
    ];
  };

  networking = {
    hostName = "Akitsushima";
    useDHCP = false;
  };
  systemd.network.networks."20-ethernet" = {
    matchConfig.Name = "en*";
    address = [ "192.168.1.72/24" ];
    routes = [
      { Gateway = "192.168.1.1"; }
    ];
    linkConfig.RequiredForOnline = "routable";
  };

  networking.firewall = {
    allowedTCPPorts = [
      53
      2012
      22267
    ];
    allowedUDPPorts = [ 53 ];
  };

  services = {
    qbittorrent = {
      enable = true;
      torrentingPort = 44678;
    };
    sing-box.enable = true;
    smartdns.enable = true;
    tailscale.enable = true;
  };

  virtualisation.podman.enable = true;

  virtualisation.oci-containers.containers = {
    alas = {
      image = "localhost/alas:latest";
      autoStart = true;
      extraOptions = [ "--network=host" ];
      volumes = [
        "/var/lib/alas:/app/AzurLaneAutoScript:rw"
        "/etc/localtime:/etc/localtime:ro"
      ];
    };
    android1 = mkRedroid "android1" 5555;
    android2 = mkRedroid "android2" 5556;
  };

  preservation.preserveAt."/nix/persist".directories = [
    "/var/lib/containers"
    "/var/lib/redroid"
    {
      directory = "/var/lib/alas";
      user = config.custom.mainUser;
      group = "users";
      mode = "0755";
    }
  ];
}
