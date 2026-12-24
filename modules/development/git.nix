{
  config,
  lib,
  myVars,
  pkgs,
  _class,
  ...
}:

let
  gpgEnabled = _class == "darwin" || config.custom.profile != "sandbox";
  yamlFormat = pkgs.formats.yaml { };
  deltaExe = lib.getExe pkgs.delta;
  ghExe = lib.getExe pkgs.gh;
  gitLfsExe = lib.getExe pkgs.git-lfs;
in
{
  environment.systemPackages = [ pkgs.git ];

  hjem.users.${config.custom.mainUser} = {
    packages = with pkgs; [
      delta
      gh
      git-lfs
      gitui
    ];

    xdg.config.files = {
      "git/config" = {
        generator = lib.generators.toGitINI;
        value = {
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
        };
      };

      "gh/config.yml" = {
        generator = yamlFormat.generate "gh-config.yml";
        value = {
          version = "1";
          git_protocol = "ssh";
          prompt = "enabled";
          editor = "nvim";
        };
      };

      "gh/hosts.yml" = {
        generator = yamlFormat.generate "gh-hosts.yml";
        value."github.com".user = myVars.username;
      };
    };
  };
}
