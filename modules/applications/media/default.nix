{
  config,
  lib,
  pkgs,
  _class,
  ...
}:

{
  imports = [
    ./mpv.nix
  ]
  ++ lib.optionals (_class == "nixos") [
    ./cava.nix
    ./mpd.nix
    ./ncmpcpp.nix
  ];

  config = lib.optionalAttrs (_class == "nixos") (
    lib.mkIf config.custom.desktop.enable {
      hjem.users.${config.custom.mainUser} = {
        packages = with pkgs; [
          fluidsynth
          obs-studio
          soundfont-fluid
        ];

        systemd.services.fluidsynth = {
          description = "FluidSynth Daemon";
          documentation = [ "man:fluidsynth(1)" ];
          bindsTo = [ "pipewire-pulse.service" ];
          after = [ "pipewire-pulse.service" ];
          wantedBy = [ "default.target" ];
          serviceConfig.ExecStart = "${lib.getExe pkgs.fluidsynth} -a pulseaudio -si --sample-rate 48000 ${pkgs.soundfont-fluid}/share/soundfonts/FluidR3_GM2-2.sf2";
        };
      };
    }
  );
}
