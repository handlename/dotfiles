{
  config,
  pkgs,
  ...
}:

{
  xdg.configFile."herdr-core/config.toml".source = (pkgs.formats.toml { }).generate "herdr-core-config" {
    shell = [
      "${config.home.homeDirectory}/.nix-profile/bin/fish"
      "-l"
    ];
  };
}
