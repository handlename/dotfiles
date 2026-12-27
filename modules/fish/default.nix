{
  inputs,
  ...
}:

{
  programs.fish = {
    enable = true;
    plugins = [
      {
        name = "nix-env";
        src = inputs.fish-nix-env;
      }
      {
        name = "bd";
        src = inputs.fish-bd;
      }
      {
        name = "tide";
        src = inputs.fish-tide;
      }
    ];
  };

  programs.fish.shellAliases = {
    # less
    l = "bat -p";

    # ls
    ls = "eza";
    la = "eza -a";
    ll = "eza -lh";
    lla = "eza -lah";

    # rsync
    rsync = "rsync -P";
  };

  programs.fish.shellInit = ''
    if test -d /opt/homebrew
      eval "$(/opt/homebrew/bin/brew shellenv fish)"
    end
  '';

  imports = [
    ./1password.nix
    ./aqua.nix
    ./aws.nix # bind prefix: \cxa
    ./docker.nix # bind prefix: \cxd
    ./fzf.nix
    ./git.nix # bind prefix: \cxg
    ./github.nix # bind prefix: \cxh
    ./jj.nix
    ./ssh.nix
    ./terraform.nix
    ./tide.nix
    ./zed.nix
    ./zellij.nix
  ];
}
