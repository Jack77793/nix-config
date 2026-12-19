{
  custom = {
    mainUser = "jack77793";
    development.enable = true;
    development.agents.enable = true;
    security.agenix.enable = true;
    stateVersion = "26.11";
  };

  networking.hostName = "Akatsuki";

  nixpkgs.hostPlatform = "aarch64-darwin";

  system.stateVersion = 7;
}
