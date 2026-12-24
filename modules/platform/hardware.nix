{ config, lib, ... }:

lib.mkIf (config.custom.profile != "sandbox") {
  services = {
    fwupd.enable = true;

    tuned = {
      enable = true;
      settings.dynamic_tuning = true;
      ppdSupport = true;
      ppdSettings.main.default = lib.mkDefault "balanced";
    };

    logind.settings.Login = {
      HandleLidSwitch = "suspend";
      HandlePowerKey = "suspend";
      KillUserProcesses = false;
    };

    upower.enable = true;
    power-profiles-daemon.enable = false;
    tlp.enable = false;
  };

  zramSwap = {
    enable = true;
    algorithm = "zstd";
    priority = lib.mkDefault 100;
    memoryPercent = lib.mkDefault 50;
  };

  boot.kernel.sysctl = {
    "vm.swappiness" = lib.mkDefault 160;
    "vm.watermark_boost_factor" = lib.mkDefault 0;
    "vm.watermark_scale_factor" = lib.mkDefault 125;
    "vm.page-cluster" = lib.mkDefault 0;
  };

  preservation.preserveAt."/nix/persist".directories = [
    # Keep user and group explicit. The NixOS fwupd module does not set them in
    # serviceConfig. The upstream unit file sets them inside the package.
    {
      directory = "/var/lib/fwupd";
      user = "fwupd-refresh";
      group = "fwupd-refresh";
      mode = "0755";
    }
    "/var/lib/upower"
  ];
}
