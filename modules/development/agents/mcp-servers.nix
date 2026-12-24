{ lib, pkgs }:

let
  jsonFormat = pkgs.formats.json { };

  sharedChromeDevtoolsArgs = [
    "-y"
    "chrome-devtools-mcp@latest"
    "--no-usage-statistics"
  ];
  sharedChromeFlags = [
    "--isolated"
    "--chromeArg=--no-first-run"
    "--chromeArg=--no-default-browser-check"
    "--chromeArg=--disable-search-engine-choice-screen"
    "--chromeArg=--disable-blink-features=AutomationControlled"
  ];

  linux = {
    chrome-devtools = {
      command = "${pkgs.nodejs}/bin/npx";
      args =
        sharedChromeDevtoolsArgs
        ++ [
          "--executable-path=${pkgs.chromium}/bin/chromium"
          "--headless"
        ]
        ++ sharedChromeFlags;
    };
    nixos.command = "${pkgs.mcp-nixos}/bin/mcp-nixos";
  };

  darwin = {
    chrome-devtools = {
      command = "${pkgs.nodejs}/bin/npx";
      env.PATH = "${pkgs.nodejs}/bin:/usr/bin:/bin:/usr/sbin:/sbin";
      args =
        sharedChromeDevtoolsArgs
        ++ [
          "--executable-path=${lib.getExe pkgs.google-chrome}"
        ]
        ++ sharedChromeFlags;
    };
  };
in
{
  inherit linux;

  darwinJson = jsonFormat.generate "mcp-darwin.json" {
    mcpServers = darwin;
  };

  linuxJson = jsonFormat.generate "mcp.json" {
    mcpServers = lib.mapAttrs (_: server: server // { type = "stdio"; }) linux;
  };
}
