{
  config,
  lib,
  pkgs,
  ...
}:

lib.mkIf config.custom.development.uv.enable {
  hjem.users.${config.custom.mainUser} = {
    packages = [ pkgs.uv ];

    xdg.config.files."uv/uv.toml" = {
      generator = (pkgs.formats.toml { }).generate "uv.toml";
      value = {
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
  };
}
