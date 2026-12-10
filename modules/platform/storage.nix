{ config, lib, ... }:

lib.mkMerge [
  {
    preservation = {
      enable = lib.mkDefault true;
      preserveAt."/nix/persist" = {
        commonMountOptions = [ "x-gvfs-hide" ];
        directories = [
          "/var/log"
          "/var/lib/systemd/coredump"
          "/var/lib/nixos"
        ];
        files = [
          {
            file = "/etc/machine-id";
            inInitrd = true;
            how = "symlink";
          }
          {
            file = "/etc/ssh/ssh_host_rsa_key";
            how = "symlink";
            configureParent = true;
          }
          {
            file = "/etc/ssh/ssh_host_rsa_key.pub";
            how = "symlink";
            configureParent = true;
          }
          {
            file = "/etc/ssh/ssh_host_ed25519_key";
            how = "symlink";
            configureParent = true;
          }
          {
            file = "/etc/ssh/ssh_host_ed25519_key.pub";
            how = "symlink";
            configureParent = true;
          }
        ];
      };
    };

    systemd.suppressedSystemUnits = [ "systemd-machine-id-commit.service" ];
  }
  (lib.mkIf config.custom.hostDefaults.enable {
    services = {
      btrfs.autoScrub = {
        enable = true;
        interval = "weekly";
      };

      snapper.configs.home = {
        SUBVOLUME = "/home";
        ALLOW_USERS = [ config.custom.mainUser ];
        TIMELINE_CREATE = true;
        TIMELINE_CLEANUP = true;

        TIMELINE_LIMIT_HOURLY = 6;
        TIMELINE_LIMIT_DAILY = 7;
        TIMELINE_LIMIT_WEEKLY = 0;
        TIMELINE_LIMIT_MONTHLY = 4;
        TIMELINE_LIMIT_QUARTERLY = 2;
        TIMELINE_LIMIT_YEARLY = 0;
      };

      smartd.enable = true;
    };

    preservation.preserveAt."/nix/persist".directories = [
      {
        directory = "/var/lib/AccountsService";
        mode = "0775";
      }
    ];
  })
]
