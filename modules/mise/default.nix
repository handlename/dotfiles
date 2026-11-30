{
  config,
  ...
}:

let

in
{
  programs.mise = {
    enable = true;
    enableFishIntegration = true;
    globalConfig = {
      settings = {
        # install_before = "14d"; # needs mise v2026.04
        disable_backends = [
          "asdf"
          "vfox"
        ];
        experimental = true;
      };

      env = {
        _.path = [
          "${config.home.homeDirectory}/bin"
          "${config.home.homeDirectory}/.local/bin"
        ];
        SHELL = "${config.home.homeDirectory}/.nix-profile/bin/fish";
        EDITOR = "hx";
        PAGER = "bat -p";
        XDG_CACHE_HOME = "${config.xdg.cacheHome}";
        XDG_CONFIG_HOME = "${config.xdg.configHome}";
        XDG_DATA_HOME = "${config.xdg.dataHome}";
        XDG_STATE_HOME = "${config.xdg.stateHome}";

        # https://developer.hashicorp.com/terraform/cli/config/environment-variables#tf_plugin_cache_dir
        TF_PLUGIN_CACHE_DIR = "${config.home.homeDirectory}/.terraform.d/plugin-cache";

        ZELLIJ_LAYOUT_DIR = "${config.xdg.configHome}/zellij/layouts";
        ZELLIJ_LAYOUT_ROOT = "${config.home.homeDirectory}";
      };

      tools = {
        usage = "latest";
        go = "latest";
        node = "latest";
      };
    };
  };
}
