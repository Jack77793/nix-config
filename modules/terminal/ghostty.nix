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
in
lib.mkIf config.custom.desktop.enable {
  # Installed via Homebrew cask on macOS (modules/applications/homebrew.nix).
  hjem.users.${config.custom.mainUser} = {
    packages = lib.optionals isLinux [ pkgs.ghostty ];

    xdg = {
      config.files = {
        "ghostty/config" = {
          generator = keyValueFormat.generate "ghostty-config";
          value = {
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
        };
      }
      // lib.optionalAttrs isLinux {
        "systemd/user/app-com.mitchellh.ghostty.service".source =
          "${pkgs.ghostty}/share/systemd/user/app-com.mitchellh.ghostty.service";
      };

      # Link directly instead of `dbus.packages` to avoid eval-time IFD (`readDir` on pkg).
      data.files = lib.optionalAttrs isLinux {
        "dbus-1/services/com.mitchellh.ghostty.service".source =
          "${pkgs.ghostty}/share/dbus-1/services/com.mitchellh.ghostty.service";
      };
    };
  };
}
