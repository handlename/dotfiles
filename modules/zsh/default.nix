{
  config,
  ...
}:

{
  programs.zsh = {
    enable = true;
    dotDir = config.home.homeDirectory;

    envExtra = ''
      path=("/Applications/Obsidian.app/Contents/MacOS" "$HOME/.local/bin" "$HOME/bin" $path)
    '';

    initContent = ''
      if [[ -d /opt/homebrew ]]; then
        eval "$(/opt/homebrew/bin/brew shellenv)"
      fi
    '';
  };
}
