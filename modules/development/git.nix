{
  config,
  lib,
  myVars,
  pkgs,
  ...
}:

let
  gpgEnabled = (config.custom.profile or null) != "sandbox";
  deltaExe = lib.getExe pkgs.delta;
  ghExe = lib.getExe pkgs.gh;
  gitLfsExe = lib.getExe pkgs.git-lfs;
in
lib.mkMerge [
  # git + git-lfs + delta
  {
    environment.systemPackages = [ pkgs.git ];

    home-manager.users.${config.custom.mainUser} = {
      home.packages = with pkgs; [
        delta
        git-lfs
      ];

      xdg.configFile."git/config".text = lib.generators.toGitINI (
        {
          user = {
            name = myVars.username;
            email = myVars.useremail;
          }
          // lib.optionalAttrs gpgEnabled {
            signingKey = "CAE07E085EB3F663";
          };
          init.defaultBranch = "master";
          push.autoSetupRemote = true;
          log.date = "iso";
          commit.gpgSign = gpgEnabled;
          tag.gpgSign = gpgEnabled;
          filter.lfs = {
            clean = "${gitLfsExe} clean -- %f";
            process = "${gitLfsExe} filter-process";
            required = true;
            smudge = "${gitLfsExe} smudge -- %f";
          };
          pager = {
            blame = deltaExe;
            diff = deltaExe;
            log = deltaExe;
            reflog = deltaExe;
            show = deltaExe;
          };
          interactive.diffFilter = "${deltaExe} --color-only";
          delta = {
            line-numbers = true;
            diff-so-fancy = true;
          };
          credential = {
            "https://github.com".helper = [
              ""
              "${ghExe} auth git-credential"
            ];
            "https://gist.github.com".helper = [
              ""
              "${ghExe} auth git-credential"
            ];
          };
        }
        // lib.optionalAttrs gpgEnabled {
          gpg = {
            format = "openpgp";
            openpgp.program = lib.getExe pkgs.gnupg;
          };
        }
      );
    };
  }

  # GitHub CLI
  {
    home-manager.users.${config.custom.mainUser} = {
      home.packages = [ pkgs.gh ];

      xdg.configFile = {
        "gh/config.yml".text = ''
          version: "1"
          git_protocol: ssh
          prompt: enabled
          editor: nvim
        '';

        "gh/hosts.yml".text = ''
          github.com:
            user: ${myVars.username}
        '';
      };
    };
  }

  # gitui
  {
    home-manager.users.${config.custom.mainUser}.home.packages = [ pkgs.gitui ];
  }
]
