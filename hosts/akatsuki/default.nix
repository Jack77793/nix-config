{
  config,
  lib,
  pkgs,
  ...
}:

{
  custom = {
    mainUser = "jack77793";
    development.enable = true;
    security.agenix.enable = true;
    stateVersion = "26.11";
  };

  networking.hostName = "Akatsuki";

  nixpkgs.hostPlatform = "aarch64-darwin";

  system.stateVersion = 7;

  home-manager.users.${config.custom.mainUser} = {
    home.file = lib.mapAttrs' (name: source: {
      name = ".gemini/config/skills/${name}";
      value = {
        inherit source;
        recursive = true;
      };
    }) (import ../../modules/development/agents/skills.nix { inherit pkgs; });

    programs.antigravity-cli = {
      enable = true;
      package = null;
      mutableSettings = true;
      mcpServers.chrome-devtools = {
        command = "${pkgs.nodejs}/bin/npx";
        env.PATH = "${pkgs.nodejs}/bin:/usr/bin:/bin:/usr/sbin:/sbin";
        args = [
          "-y"
          "chrome-devtools-mcp@latest"
          "--no-usage-statistics"
          "--executable-path=${lib.getExe pkgs.google-chrome}"
          "--isolated"
          "--chromeArg=--no-first-run"
          "--chromeArg=--no-default-browser-check"
          "--chromeArg=--disable-search-engine-choice-screen"
          "--chromeArg=--disable-blink-features=AutomationControlled"
        ];
      };
    };
  };
}
