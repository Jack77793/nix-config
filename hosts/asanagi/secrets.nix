{
  config,
  mySecrets,
  ...
}:

{
  age.secrets = {
    "sing-box-tun.json" = {
      file = "${mySecrets}/sing-box-tun.json.age";
      path = "/etc/sing-box/config.json";
    };
    "chromium" = {
      file = "${mySecrets}/chromium.age";
      mode = "0400";
      owner = config.custom.mainUser;
      group = "users";
    };
    "gemini" = {
      file = "${mySecrets}/gemini.age";
      mode = "0400";
      owner = config.custom.mainUser;
    };
    "deepseek" = {
      file = "${mySecrets}/deepseek.age";
      mode = "0400";
      owner = config.custom.mainUser;
    };
  };
}
