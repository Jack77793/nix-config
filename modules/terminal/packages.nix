{
  config,
  lib,
  pkgs,
  _class,
  ...
}:

{
  home-manager.users.${config.custom.mainUser}.home.packages =
    with pkgs;
    [
      duf
      file
      gawk
      gdu
      gnumake
      gnused
      gnutar
      nixfmt
      p7zip
      rsync
      squashfsTools
      unrar
      unzipNLS
      wget
      which
      whois
      xxd
      xz
      zip
      zstd
    ]
    ++ lib.optionals (_class == "nixos" && config.custom.hostDefaults.enable) [
      alsa-utils
      lm_sensors
      net-tools
      pciutils
      usbutils
      vulkan-tools
    ];
}
