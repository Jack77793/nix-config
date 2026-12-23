{
  config,
  lib,
  pkgs,
  ...
}:

let
  tomlFormat = pkgs.formats.toml { };
in
lib.mkIf config.custom.development.uv.enable {
  home-manager.users.${config.custom.mainUser} = {
    home.packages = [ pkgs.uv ];

    xdg.configFile."uv/uv.toml".source = tomlFormat.generate "uv.toml" {
      exclude-newer = "3 days ago";
      pip = {
        extra-index-url = [
          "https://mirrors.bfsu.edu.cn/pypi/web/simple"
          "https://mirror.nju.edu.cn/pypi/web/simple"
          "https://mirrors.tuna.tsinghua.edu.cn/pypi/web/simple"
        ];
        index-strategy = "unsafe-best-match";
      };
      python-downloads = "never";
      python-preference = "only-system";
    };
  };
}
