{
  config,
  lib,
  pkgs,
  ...
}:

let
  sharedInterfaceSettings = {
    font-name = "sans-serif 12";
    clock-format = "24h";
    clock-show-seconds = true;
    clock-show-weekday = true;
    show-battery-percentage = true;
  };

  gnomeExtensions = with pkgs.gnomeExtensions; [
    appindicator
    alphabetical-app-grid
    caffeine
    clipboard-indicator
    gsconnect
  ];
in
lib.mkMerge [
  # Shared desktop dconf defaults
  (lib.mkIf config.custom.desktop.enable {
    programs.dconf.profiles.user.databases = [
      {
        settings = {
          "org/gnome/desktop/interface" = sharedInterfaceSettings // {
            document-font-name = "sans-serif 12";
            monospace-font-name = "monospace 12";
            icon-theme = "Papirus";
          };
          "org/gnome/desktop/wm/preferences" = {
            button-layout = "appmenu:minimize,maximize,close";
            titlebar-font = "sans-serif 11";
          };
          "org/gnome/nautilus/list-view".default-visible-columns = [
            "name"
            "size"
            "date_modified"
            "detailed_type"
          ];
        };
      }
    ];
  })

  (lib.mkIf (config.custom.desktop.gui == "gnome") (
    lib.mkMerge [
      # Core GNOME desktop & apps
      {
        environment = {
          gnome.excludePackages = with pkgs; [
            gnome-tour
            gnome-user-docs
          ];
          pathsToLink = [
            "/share/nautilus-python/extensions"
          ];
          sessionVariables = {
            GST_PLUGIN_SYSTEM_PATH_1_0 = lib.makeSearchPathOutput "lib" "lib/gstreamer-1.0" [
              pkgs.gst_all_1.gst-plugins-good
              pkgs.gst_all_1.gst-plugins-bad
              pkgs.gst_all_1.gst-plugins-ugly
              pkgs.gst_all_1.gst-libav
            ];
            NAUTILUS_4_EXTENSION_DIR = "/run/current-system/sw/lib/nautilus/extensions-4";
          };
          systemPackages = with pkgs; [
            nautilus
            nautilus-python
          ];
        };

        home-manager.users.${config.custom.mainUser}.home.packages = with pkgs; [
          citations
          decibels
          endeavour
          fractal
          gnome-calendar
          gnome-characters
          gnome-clocks
          gnome-logs
          gnome-shell-extensions
          gnome-sound-recorder
          gnome-system-monitor
          gnome-weather
          loupe
          newsflash
          papers
          papirus-icon-theme
          resources
          snapshot
          tangram
        ];

        i18n.inputMethod = {
          enable = true;
          ibus.engines = with pkgs.ibus-engines; [
            anthy
            rime
          ];
          type = "ibus";
        };

        programs.dconf.profiles.gdm.databases = [
          {
            settings."org/gnome/desktop/interface" = sharedInterfaceSettings;
          }
        ];

        services = {
          desktopManager.gnome.enable = true;
          displayManager.gdm.enable = true;
          gnome = {
            core-apps.enable = false;
            core-developer-tools.enable = false;
            games.enable = false;
            sushi.enable = true;
          };
          xserver.enable = false;
        };
      }

      # GNOME Shell extensions & GSConnect firewall
      {
        home-manager.users.${config.custom.mainUser}.home.packages = gnomeExtensions;

        programs.dconf.profiles.user.databases = [
          {
            settings."org/gnome/shell" = {
              disable-user-extensions = false;
              enabled-extensions = map (ext: ext.extensionUuid) gnomeExtensions;
            };
          }
        ];

        networking.firewall = {
          allowedTCPPortRanges = [
            {
              from = 1714;
              to = 1764;
            }
          ];
          allowedUDPPortRanges = [
            {
              from = 1714;
              to = 1764;
            }
          ];
        };
      }

      # Pointer cursor
      {
        environment.sessionVariables = {
          XCURSOR_SIZE = "32";
          XCURSOR_THEME = "Adwaita";
        };

        programs.dconf.profiles.user.databases = [
          {
            settings."org/gnome/desktop/interface" = {
              cursor-size = lib.gvariant.mkInt32 32;
              cursor-theme = "Adwaita";
            };
          }
        ];

        home-manager.users.${config.custom.mainUser}.xdg.dataFile."icons/default/index.theme".text = ''
          [Icon Theme]
          Name=Default
          Comment=Default Cursor Theme
          Inherits=Adwaita
        '';
      }

      # Qt / Kvantum theming
      {
        qt.enable = true;

        environment.sessionVariables = {
          QT_QPA_PLATFORMTHEME = "adwaita";
          QT_STYLE_OVERRIDE = "kvantum";
        };

        home-manager.users.${config.custom.mainUser} = {
          home.packages = with pkgs; [
            libsForQt5.qtstyleplugin-kvantum
            qadwaitadecorations
            qadwaitadecorations-qt6
            qt6Packages.qtstyleplugin-kvantum
          ];

          xdg.configFile."Kvantum/kvantum.kvconfig".text = ''
            [General]
            theme=KvArc
          '';
        };
      }

      # Bluetooth MPRIS proxy
      {
        systemd.user.services.mpris-proxy = {
          description = "Proxy forwarding Bluetooth MIDI controls via MPRIS2 to control media players";
          bindsTo = [ "bluetooth.target" ];
          after = [ "bluetooth.target" ];
          wantedBy = [ "bluetooth.target" ];
          serviceConfig = {
            Type = "simple";
            ExecStart = lib.getExe' pkgs.bluez "mpris-proxy";
          };
        };
      }
    ]
  ))
]
