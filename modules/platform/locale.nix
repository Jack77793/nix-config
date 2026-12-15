{ config, lib, ... }:

{
  time.timeZone = lib.mkDefault "Asia/Shanghai";

  i18n = lib.mkIf config.custom.hostDefaults.enable {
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
}
