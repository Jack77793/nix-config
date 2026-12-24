{
  config,
  lib,
  pkgs,
  ...
}:

{
  hjem.users.${config.custom.mainUser} = {
    packages =
      with pkgs;
      [
        bat
        eza
        fastfetch
        fzf
        htop
        jq
        ripgrep
      ]
      ++ lib.optional config.custom.desktop.enable pkgs.ripgrep-all;

    xdg.config.files = {
      "bat/config".text = ''
        --theme='Nord'
      '';

      "fastfetch/config.jsonc" = {
        generator = (pkgs.formats.json { }).generate "fastfetch.jsonc";
        value = {
          display.size.maxPrefix = "TB";
          modules = [
            "title"
            "separator"
            "os"
            "host"
            "kernel"
            "uptime"
            "packages"
            "shell"
            "display"
            "de"
            "wm"
            "terminal"
            "terminalfont"
            "cpu"
            "gpu"
            "memory"
            "swap"
            "disk"
            "localip"
            "battery"
            "poweradapter"
            "locale"
            "break"
            "colors"
          ];
        };
      };

      "htop/htoprc" = {
        generator = (pkgs.formats.keyValue { }).generate "htoprc";
        value = {
          delay = 5;
          highlight_base_name = 1;
          left_meter_modes = "1 1 2 2";
          left_meters = "LeftCPUs2 CPU System Tasks";
          right_meter_modes = "1 1 2 2";
          right_meters = "RightCPUs2 MemorySwap LoadAverage Uptime";
          show_cpu_frequency = 1;
          show_cpu_temperature = 1;
          show_cpu_usage = 1;
          show_program_path = 1;
        };
      };
    };
  };
}
