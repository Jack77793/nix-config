{
  config,
  lib,
  pkgs,
  _class,
  ...
}:

let
  isDarwin = _class == "darwin";
  isLinux = _class == "nixos";

  keyValueFormat = pkgs.formats.keyValue {
    listsAsDuplicateKeys = true;
    mkKeyValue = lib.generators.mkKeyValueDefault { } " = ";
  };

  settings = {
    bold-color = "bright";
    shell-integration-features = "no-ssh-terminfo";
    theme = "Nord";
    window-height = 36;
    window-width = 128;
  }
  // lib.optionalAttrs isDarwin {
    font-family = "Sarasa Fixed SC";
    font-size = 16;
    macos-titlebar-style = "tabs";
    window-theme = "auto";
  }
  // lib.optionalAttrs isLinux {
    font-family = "monospace";
    font-size = 15;
    gtk-single-instance = false;
    window-theme = "ghostty";
  };
in
lib.mkIf config.custom.desktop.enable (
  lib.mkMerge [
    {
      # Installed via Homebrew cask on macOS (modules/applications/homebrew.nix).
      home-manager.users.${config.custom.mainUser} = {
        home.packages = lib.optionals isLinux [ pkgs.ghostty ];

        xdg.configFile = {
          "ghostty/config".source = keyValueFormat.generate "ghostty-config" settings;
        }
        // lib.optionalAttrs isLinux {
          "systemd/user/app-com.mitchellh.ghostty.service".source =
            "${pkgs.ghostty}/share/systemd/user/app-com.mitchellh.ghostty.service";
        };
      };
    }
    (lib.optionalAttrs isLinux {
      services.dbus.packages = [ pkgs.ghostty ];
    })
  ]
)
