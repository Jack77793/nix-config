{
  config,
  lib,
  pkgs,
  _class,
  ...
}:

{
  hjem.users.${config.custom.mainUser}.packages =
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
    ++ lib.optionals (_class == "nixos" && config.custom.profile != "sandbox") [
      alsa-utils
      lm_sensors
      net-tools
      pciutils
      usbutils
      vulkan-tools
    ];
}
