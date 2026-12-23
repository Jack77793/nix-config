{
  config,
  lib,
  pkgs,
  ...
}:

let
  jsonFormat = pkgs.formats.json { };
in
{
  home-manager.users.${config.custom.mainUser} = lib.mkMerge [
    # bat
    {
      home.packages = [ pkgs.bat ];
      xdg.configFile."bat/config".text = ''
        --theme='Nord'
      '';
    }

    # fastfetch
    {
      home.packages = [ pkgs.fastfetch ];
      xdg.configFile."fastfetch/config.jsonc".source = jsonFormat.generate "fastfetch-config.jsonc" {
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
    }

    # htop
    {
      home.packages = [ pkgs.htop ];
      xdg.configFile."htop/htoprc".text = ''
        delay=5
        highlight_base_name=1
        left_meter_modes=1 1 2 2
        left_meters=LeftCPUs2 CPU System Tasks
        right_meter_modes=1 1 2 2
        right_meters=RightCPUs2 MemorySwap LoadAverage Uptime
        show_cpu_frequency=1
        show_cpu_temperature=1
        show_cpu_usage=1
        show_program_path=1
      '';
    }

    # Unconfigured CLI tools
    {
      home.packages =
        with pkgs;
        [
          eza
          fzf
          jq
          ripgrep
        ]
        ++ lib.optional config.custom.desktop.enable pkgs.ripgrep-all;
    }
  ];
}
