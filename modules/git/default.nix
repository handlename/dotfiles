{
  config,
  lib,
  pkgs,
  ...
}:

let
  # SSH public key used both for signing and for local signature verification.
  signingKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAINTVcp7Sd0Z99l0sQ6wIvaS4sq7an3AnpZ3ZOxZfxwWT";

  # Agent signing (see README.md). The key and the agent directories are
  # machine-specific and written by `agent-signing-setup`.
  agentSigningKey = "${config.xdg.configHome}/git/agent_signing";
  agentSshSign = "${config.home.homeDirectory}/.local/bin/agent-ssh-sign";
in
{
  programs.git = {
    enable = true;

    settings = {
      user = {
        name = "NAGATA Hiroaki";
        email = "nagata@handlena.me";
      };

      alias = {
        # add
        a = "add";
        aa = "add -A :/";
        au = "add -u :/";

        # commit
        ca = "commit --amend";
        cm = "commit -m";

        # checkout
        co = "checkout";

        # diff
        d = "diff";
        dc = "diff --cached";

        # log
        l = "log";
        lo = "log --oneline";
        ls = "log --stat";

        patch = "diff --no-prefix";
        pl = "pull";
        pr = "pull-request";

        # stash
        sl = "stash list";
        sp = "stash pop";
        ss = "stash save";

        # status
        st = "status";

        # switch
        sw = "switch";

        # shorthand
        clear = "!sh -c 'git reset HEAD && git checkout :/ && git clean -df'";
        find = "!git ls-files | grep -i";
        sync = "fetch --prune origin";
      };
      core = {
        editor = "vim";
        ignorecase = "false";
        precomposeunicode = "true";
        quotepath = "false";
      };

      color = {
        diff = "auto";
        status = "auto";
        branch = "auto";
      };

      merge = {
        ff = "true";
      };

      pull = {
        default = "current";
        rebase = "true";
      };

      push = {
        default = "current";
      };

      ghq = {
        root = "/Users/${config.home.username}/src";
      };

      secrets = {
        providers = "git secrets --aws-provider";

        patterns = [
          "(A3T[A-Z0-9]|AKIA|AGPA|AIDA|AROA|AIPA|ANPA|ANVA|ASIA)[A-Z0-9]{16}"
          "(\"|')?(AWS|aws|Aws)?_?(SECRET|secret|Secret)?_?(ACCESS|access|Access)?_?(KEY|key|Key)(\"|')?\\s*(:|=>|=)\\s*(\"|')?[A-Za-z0-9/\\+=]{40}(\"|')?"
          "(\"|')?(AWS|aws|Aws)?_?(ACCOUNT|account|Account)_?(ID|id|Id)?(\"|')?\\s*(:|=>|=)\\s*(\"|')?[0-9]{4}\\-?[0-9]{4}\\-?[0-9]{4}(\"|')?"
          "-----BEGIN .*PRIVATE KEY-----"
          "xox[bp]-[0-9]+-[a-zA-Z0-9]+"
        ];

        allowed = [
          "AKIAIOSFODNN7EXAMPLE"
          "wJalrXUtnFEMI/K7MDENG/bPxRfiCYEXAMPLEKEY"
          "GOPRIVATE"
        ];
      };

      init = {
        templateDir = "~/.git-templates/git-secrets";
        defaultBranch = "main";
      };
    };

    ignores = [
      "*.local"
      "*.local.md"
      ".mise.local.toml"
      ".DS_Store"

      # for AI Agents
      ".antigravitycli/"
      ".claude/*.lock"
      ".claude/.commit-allowed"
      ".omc/"
      ".serena/"
      "docs/superpowers/"
      ".superpowers/"
      ".playwright-cli/"
    ];

    includes =
      (
        if pkgs.stdenv.hostPlatform.isDarwin then
          [
            {
              contents = {
                user = {
                  signingkey = signingKey;
                };
                gpg = {
                  format = "ssh";
                };
                gpg."ssh" = {
                  program = "/Applications/1Password.app/Contents/MacOS/op-ssh-sign";
                  allowedSignersFile = "${config.xdg.configHome}/git/allowed_signers";
                };
                commit = {
                  gpgsign = "true";
                };
              };
            }
          ]
        else
          [ ]
      )
      # Machine-local settings, e.g. agent signing (see README.md). Git skips it when absent.
      # Must come after the 1Password include: git lets later settings win.
      ++ [
        { path = "${config.xdg.configHome}/git/config.local"; }
      ];

  };

  programs.diff-highlight = {
    enable = true;
    enableGitIntegration = true;
  };

  # allowed_signers lets `git verify-commit` / `%G?` validate SSH signatures locally.
  xdg.configFile."git/allowed_signers".text = ''
    nagata@handlena.me ${signingKey}
  '';

  # Signs with the key file only: an inherited SSH_AUTH_SOCK (e.g. a locked 1Password agent) could block ssh-keygen.
  home.file.".local/bin/agent-ssh-sign" = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
    executable = true;
    text = ''
      #!/bin/sh
      unset SSH_AUTH_SOCK
      exec /usr/bin/ssh-keygen "$@"
    '';
  };

  xdg.configFile."git/agent_signing.gitconfig" = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
    text = ''
      [user]
        signingkey = ${agentSigningKey}
      [gpg "ssh"]
        program = ${agentSshSign}
    '';
  };

  home.file."bin/agent-signing-setup" = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
    source = ./agent-signing-setup.sh;
    executable = true;
  };
}
