{
  config,
  _class,
  lib,
  pkgs,
  ...
}:

{
  imports = [
    ./nix.nix
  ]
  ++ lib.optionals (_class == "darwin") [
    ./darwin.nix
  ]
  ++ lib.optionals (_class == "nixos") [
    ./boot.nix
    ./storage.nix
    ./hardware.nix
  ];

  config = lib.optionalAttrs (_class == "nixos") {
    time.timeZone = lib.mkDefault "Asia/Shanghai";

    i18n = lib.mkIf (config.custom.profile != "sandbox") {
      defaultLocale = "en_US.UTF-8";
      extraLocaleSettings = lib.genAttrs [
        "LC_ADDRESS"
        "LC_IDENTIFICATION"
        "LC_MEASUREMENT"
        "LC_MONETARY"
        "LC_NAME"
        "LC_NUMERIC"
        "LC_PAPER"
        "LC_TELEPHONE"
        "LC_TIME"
      ] (_: "zh_CN.UTF-8");
    };

    environment.systemPackages = lib.mkIf (config.custom.profile != "sandbox") (
      with pkgs;
      [
        btrfs-progs
        dosfstools
        e2fsprogs
        exfatprogs
        kexec-tools
        psmisc
        smartmontools
        xfsprogs
      ]
    );
  };
}
