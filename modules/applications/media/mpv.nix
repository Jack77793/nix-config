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

  mpvPackage =
    if isLinux then
      pkgs.mpv.override {
        scripts = with pkgs.mpvScripts; [
          mpris
          thumbfast
          uosc
        ];
      }
    else
      pkgs.mpv;
in
lib.mkIf config.custom.desktop.enable {
  hjem.users.${config.custom.mainUser} = {
    packages = [ mpvPackage ];

    xdg.config.files."mpv/mpv.conf" = {
      generator = (pkgs.formats.keyValue { }).generate "mpv.conf";
      value = {
        audio-pitch-correction = "yes";
        cache = "yes";
        cache-on-disk = "no";
        cache-secs = 300;
        cscale = "ewa_lanczossharp";
        embeddedfonts = "no";
        icc-profile-auto = "yes";
        interpolation = "yes";
        profile = "high-quality";
        scale = "ewa_lanczossharp";
        screenshot-format = "png";
        sub-ass-style-overrides = "FontName=sans-serif";
        sub-auto = "fuzzy";
        tscale = "oversample";
        vf = ''lavfi="fps=fps=60:round=down"'';
        video-sync = "display-resample";
        volume-max = 100;
      }
      // lib.optionalAttrs isDarwin {
        hwdec = "videotoolbox";
        ytdl-raw-options = "cookies-from-browser=chrome";
      }
      // lib.optionalAttrs isLinux {
        border = "yes";
        hwdec = "vaapi";
        osd-bar = "no";
        vo = "dmabuf-wayland";
        ytdl-raw-options = "cookies-from-browser=chromium";
      };
    };
  };
}
