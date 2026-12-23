{
  config,
  lib,
  pkgs,
  ...
}:

let
  homeDir = config.users.users.${config.custom.mainUser}.home;
  mpdDataDir = "${homeDir}/.local/share/mpd";
  mpdConf = pkgs.writeText "mpd.conf" ''
    music_directory     "${homeDir}/Music"
    playlist_directory  "${mpdDataDir}/playlists"
    db_file             "${mpdDataDir}/tag_cache"
    state_file          "${mpdDataDir}/state"
    sticker_file        "${mpdDataDir}/sticker.sql"
    bind_to_address     "127.0.0.1"

    restore_paused "yes"
    auto_update "yes"
    replaygain "track"
    replaygain_preamp "0"
    replaygain_missing_preamp "0"
    filesystem_charset "UTF-8"

    audio_output {
        type "pipewire"
        name "MPD PipeWire Output"
    }
    audio_output {
        type "fifo"
        name "MPD FIFO Output"
        path "/tmp/mpd.fifo"
        format "44100:16:2"
    }
  '';
in
lib.mkIf config.custom.desktop.enable (
  lib.mkMerge [
    # MPD
    {
      home-manager.users.${config.custom.mainUser}.home = {
        packages = [ pkgs.mpd ];
        sessionVariables = {
          MPD_HOST = "127.0.0.1";
          MPD_PORT = "6600";
        };
      };

      systemd.user.services.mpd = {
        description = "Music Player Daemon";
        after = [
          "network.target"
          "sound.target"
        ];
        wantedBy = [ "default.target" ];
        serviceConfig = {
          Type = "notify";
          ExecStartPre = "${pkgs.coreutils}/bin/mkdir -p ${lib.escapeShellArg mpdDataDir} ${lib.escapeShellArg "${mpdDataDir}/playlists"}";
          ExecStart = "${lib.getExe pkgs.mpd} --no-daemon ${mpdConf}";
        };
      };
    }

    # mpd-mpris
    {
      home-manager.users.${config.custom.mainUser}.home.packages = [ pkgs.mpd-mpris ];

      systemd.user.services.mpd-mpris = {
        description = "mpd-mpris: An implementation of the MPRIS protocol for MPD";
        after = [ "mpd.service" ];
        requires = [ "mpd.service" ];
        wantedBy = [ "default.target" ];
        serviceConfig = {
          Type = "dbus";
          BusName = "org.mpris.MediaPlayer2.mpd";
          Restart = "on-failure";
          RestartSec = "5s";
          ExecStart = "${lib.getExe pkgs.mpd-mpris} -no-instance";
        };
      };
    }
  ]
)
