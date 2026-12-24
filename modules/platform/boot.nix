{
  config,
  lib,
  pkgs,
  ...
}:

let
  isHost = config.custom.profile != "sandbox";
in
lib.mkMerge [
  {
    assertions = [
      {
        assertion = !config.boot.lanzaboote.enable || isHost;
        message = "boot.lanzaboote.enable is not supported with the sandbox profile.";
      }
    ];

    boot = {
      kernelPackages = lib.mkDefault pkgs.linuxPackages_latest;
      loader = {
        systemd-boot.enable = lib.mkDefault true;
        efi.canTouchEfiVariables = lib.mkDefault true;
      };
    };
  }

  (lib.mkIf isHost {
    boot.loader = {
      systemd-boot = {
        configurationLimit = 12;
        consoleMode = "max";
      };
      timeout = 5;
    };

    console = {
      font = "Lat2-Terminus16";
      keyMap = "us";
      # useXkbConfig = true; # use xkb.options in tty.
    };
  })

  (lib.mkIf (isHost && config.boot.lanzaboote.enable) {
    environment.systemPackages = [ pkgs.sbctl ];

    boot = {
      # Lanzaboote replaces systemd-boot while reusing EFI settings.
      loader.systemd-boot.enable = lib.mkForce false;

      lanzaboote = {
        pkiBundle = "/var/lib/sbctl";
      };
    };

    preservation.preserveAt."/nix/persist".directories = [
      {
        directory = "/var/lib/sbctl";
        mode = "0700";
      }
    ];
  })
]
