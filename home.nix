{
  config,
  lib,
  pkgs,
  username,
  ...
}:

with lib;

{

  # Home Manager needs a bit of information about you and the paths it should
  # manage.
  home.username = username;
  home.homeDirectory = lib.mkForce "/Users/${config.home.username}";

  # This value determines the Home Manager release that your configuration is
  # compatible with. This helps avoid breakage when a new Home Manager release
  # introduces backwards incompatible changes.
  #
  # You should not change this value, even if you update Home Manager. If you do
  # want to update the value, then make sure to first check the Home Manager
  # release notes.
  home.stateVersion = "24.05"; # Please read the comment before changing.

  imports = [
    ./modules/agent
    ./modules/alacritty
    ./modules/emacs
    ./modules/fish
    ./modules/git
    ./modules/helix
    ./modules/jujutsu
    ./modules/hammerspoon
    ./modules/herdr-core
    ./modules/hunk
    ./modules/karabiner-elements
    ./modules/lazygit
    ./modules/mise
    ./modules/nh
    ./modules/nushell
    ./modules/oh-my-posh
    ./modules/ssh
    ./modules/vim
    ./modules/worktree-setup
    ./modules/yazi
    ./modules/zellij
    ./modules/zed
    ./modules/zsh
  ];

  # The home.packages option allows you to install Nix packages into your
  # environment.
  home.packages = with pkgs; [
    # # Adds the 'hello' command to your environment. It prints a friendly
    # # "Hello, world!" when run.
    # pkgs.hello

    # # It is sometimes useful to fine-tune packages, for example, by applying
    # # overrides. You can do that directly here, just don't forget the
    # # parentheses. Maybe you want to install Nerd Fonts with a limited number of
    # # fonts?
    # (pkgs.nerdfonts.override { fonts = [ "FantasqueSansMono" ]; })

    # # You can also create simple shell scripts directly inside your
    # # configuration. For example, this adds a command 'my-hello' to your
    # # environment:
    # (pkgs.writeShellScriptBin "my-hello" ''
    #   echo "Hello, ${config.home.username}!"
    # '')

    actionlint
    awscli2
    bat
    colima
    delve
    docker
    eza
    fastfetch
    ffmpeg
    fzf
    gh
    ghq
    gibo
    git-secrets
    glib
    glow
    gnupg
    golangci-lint
    gopls # install via nixpkgs-unstable
    goreleaser
    gotestsum
    gotools
    graphviz
    imagemagick
    inetutils
    jq
    jsonnet
    keychain
    kubectl # for fish `_tide_item_kubectl`
    miller
    mitmproxy
    netcat
    nginx-language-server
    nixd
    nixfmt-rfc-style
    openssl
    patchutils # for filterdiff
    pcre
    pinact
    pkg-config
    pngquant
    pstree
    readline
    ripgrep
    sleek
    taplo
    tig
    tree
    watch
    wget
    yazi
  ];

  # Home Manager is pretty good at managing dotfiles. The primary way to manage
  # plain files is through 'home.file'.
  home.file = {
    # # Building this configuration will create a copy of 'dotfiles/screenrc' in
    # # the Nix store. Activating the configuration will then make '~/.screenrc' a
    # # symlink to the Nix store copy.
    # ".screenrc".source = dotfiles/screenrc;

    # # You can also set the file content immediately.
    # ".gradle/gradle.properties".text = ''
    #   org.gradle.console=verbose
    #   org.gradle.daemon.idletimeout=3600000
    # '';
  };

  # Home Manager can also manage your environment variables through
  # 'home.sessionVariables'. These will be explicitly sourced when using a
  # shell provided by Home Manager. If you don't want to manage your shell
  # through Home Manager then you have to manually source 'hm-session-vars.sh'
  # located at either
  #
  #  ~/.nix-profile/etc/profile.d/hm-session-vars.sh
  #
  # or
  #
  #  ~/.local/state/nix/profiles/profile/etc/profile.d/hm-session-vars.sh
  #
  # or
  #
  #  /etc/profiles/per-user/{USERNAME}/etc/profile.d/hm-session-vars.sh
  #
  home.sessionVariables = {
    # EDITOR = "emacs";
  };

  xdg.enable = true;

  # Let Home Manager install and manage itself.
  programs.home-manager.enable = true;
}
