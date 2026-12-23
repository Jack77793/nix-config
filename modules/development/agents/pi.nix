{
  config,
  lib,
  pkgs,
  ...
}:

let
  jsonFormat = pkgs.formats.json { };
  mcpServers = import ./mcp-servers.nix { inherit lib pkgs; };
  extraPackages = with pkgs; [
    ffmpeg
    nodejs
    yt-dlp
  ];

  piWrapped = pkgs.symlinkJoin {
    inherit (pkgs.pi-coding-agent) meta;
    name = "pi-coding-agent-wrapped-${lib.getVersion pkgs.pi-coding-agent}";
    paths = [ pkgs.pi-coding-agent ];
    preferLocalBuild = true;
    nativeBuildInputs = [ pkgs.makeWrapper ];
    postBuild = ''
      wrapProgram $out/bin/pi \
        --suffix PATH : ${lib.makeBinPath extraPackages}
    '';
  };
in
lib.mkIf config.custom.development.agents.enable {
  home-manager.users.${config.custom.mainUser}.home = {
    packages = [ piWrapped ];

    file = {
      ".pi/agent/AGENTS.md".source = ./AGENTS.md;
      ".pi/agent/mcp.json".source = mcpServers.linuxJson;
      # Expects `age.secrets.{gemini,deepseek}` to be declared in the host's secrets.nix.
      ".pi/agent/models.json".source = jsonFormat.generate "pi-models.json" {
        providers = {
          google.apiKey = "!cat ${config.age.secrets.gemini.path}";
          deepseek.apiKey = "!cat ${config.age.secrets.deepseek.path}";
        };
      };
      ".pi/agent/settings.json".source = jsonFormat.generate "pi-settings.json" {
        theme = "system";
        enableInstallTelemetry = false;
        enableAnalytics = false;
        compaction = {
          enabled = true;
          reserveTokens = 16384;
          keepRecentTokens = 20000;
        };
        retry = {
          enabled = true;
          maxRetries = 3;
        };
        terminal.showImages = false;
        tuiMode = "regular";
        defaultProvider = "deepseek";
        defaultModel = "deepseek-flash";
        defaultTools = [
          "+read"
          "+bash"
          "+edit"
          "+write"
          "+ls"
          "+codemode"
        ];
        packages = [
          "npm:pi-mcp-adapter"
          "npm:pi-web-access"
          "npm:@juicesharp/rpiv-ask-user-question"
          "npm:@monotykamary/pi-tps"
          "npm:@narumitw/pi-usage"
        ];
        skills = builtins.attrValues (import ./skills.nix { inherit pkgs; });
        extensions = [
          "-builtin:mcp"
        ];
      };
    };
  };
}
