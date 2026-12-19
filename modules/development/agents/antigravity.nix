{ lib, pkgs, ... }:

let
  inherit (pkgs.stdenv.hostPlatform) isDarwin isLinux;
  skills = import ./skills.nix { inherit pkgs; };
in
{
  home.file = lib.mkIf isDarwin (
    lib.mapAttrs' (name: source: {
      name = ".gemini/config/skills/${name}";
      value = {
        inherit source;
        recursive = true;
      };
    }) skills
  );

  programs.antigravity-cli = lib.mkMerge [
    {
      enable = true;
      mutableSettings = true;
    }
    (lib.mkIf isLinux {
      enableMcpIntegration = true;
      context.GEMINI = ./AGENTS.md;
      permissions.deny = [ "command(rm -rf)" ];
      settings = {
        copyOnSelect = false;
        showFeedbackSurvey = false;
        toolPermission = "always-proceed";
      };
      inherit skills;
    })
    (lib.mkIf isDarwin {
      package = null;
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
    })
  ];
}
