{
  config,
  lib,
  ...
}:

{
  options.custom.development.agents.enable = lib.mkEnableOption "AI coding agents";

  config = {
    assertions = [
      {
        assertion = !config.custom.development.agents.enable || config.custom.development.enable;
        message = "custom.development.agents.enable requires custom.development.enable.";
      }
    ];

    home-manager.users.${config.custom.mainUser}.imports = [ ./home.nix ];
  };
}
