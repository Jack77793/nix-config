{
  config,
  pkgs,
  ...
}:

{
  imports = [
    ./hardware-configuration.nix
    ./secrets.nix
  ];

  custom = {
    profile = "desktop";

    applications.gaming.enable = true;
    development.enable = true;
    networking.sing-box = {
      enable = true;
      tun.enable = true;
    };
    virtualization.qemu.enable = true;
  };

  system.stateVersion = "25.11";

  boot.lanzaboote.enable = true;
  networking.hostName = "Asanagi";

  services = {
    fprintd.enable = true;
    tailscale.enable = true;
  };

  virtualisation.podman.enable = true;

  programs.dconf.profiles.user.databases = [
    {
      settings."org/gnome/mutter".experimental-features = [
        "scale-monitor-framebuffer"
        "xwayland-native-scaling"
      ];
    }
  ];

  hjem.users.${config.custom.mainUser}.packages = with pkgs; [
    nvtop
  ];
}
