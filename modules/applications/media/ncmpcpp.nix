{
  config,
  lib,
  pkgs,
  ...
}:

let
  homeDir = config.users.users.${config.custom.mainUser}.home;
in
lib.mkIf config.custom.desktop.enable {
  hjem.users.${config.custom.mainUser} = {
    packages = [
      (pkgs.ncmpcpp.override { visualizerSupport = true; })
    ];

    xdg.config.files = {
      "ncmpcpp/config" = {
        generator = (pkgs.formats.keyValue { }).generate "ncmpcpp-config";
        value = {
          clock_display_seconds = "yes";
          display_volume_level = "yes";
          external_editor = "nvim";
          mpd_host = "127.0.0.1";
          mpd_music_dir = "${homeDir}/Music";
          mpd_port = 6600;
          use_console_editor = "yes";
          user_interface = "alternative";
          visualizer_data_source = "/tmp/mpd.fifo";
          visualizer_in_stereo = "yes";
          visualizer_look = "+|";
          visualizer_output_name = "MPD FIFO";
          visualizer_type = "spectrum";
        };
      };

      "ncmpcpp/bindings".text = ''
        def_key "h"
          previous_column
        def_key "j"
          scroll_down
        def_key "k"
          scroll_up
        def_key "l"
          next_column
        def_key "ctrl-u"
          page_up
        def_key "ctrl-d"
          page_down
      '';
    };
  };
}
