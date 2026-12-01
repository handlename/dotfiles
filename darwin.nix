{
  username,
  ...
}:
{
  nix = {
    optimise.automatic = true;
    settings = {
      experimental-features = "nix-command flakes";
    };
  };

  system = {
    primaryUser = username;

    keyboard = {
      enableKeyMapping = true;
      remapCapsLockToControl = true;
    };

    defaults = {
      # To fill gaps between windows.
      # Use BetterTouchTool to manage window tiling instead.
      WindowManager.EnableTiledWindowMargins = false;

      NSGlobalDomain = {
        ApplePressAndHoldEnabled = false;
        AppleShowAllExtensions = true;
        AppleShowAllFiles = true;
        AppleWindowTabbingMode = "always"; # for Zed "use_system_window_tabs"
        InitialKeyRepeat = 15; # shortest
        KeyRepeat = 2; # fastest
        NSAutomaticCapitalizationEnabled = false;
        NSAutomaticDashSubstitutionEnabled = false;
        NSAutomaticPeriodSubstitutionEnabled = false;
        NSAutomaticQuoteSubstitutionEnabled = false;
        "com.apple.keyboard.fnState" = true;
        "com.apple.trackpad.scaling" = 3.0;
      };

      ".GlobalPreferences" = {
        "com.apple.mouse.scaling" = 3.0;
      };

      dock = {
        autohide = true;
        show-recents = false;
        orientation = "left";
        persistent-apps = [];
      };

      finder = {
        AppleShowAllFiles = true;
        AppleShowAllExtensions = true;
      };

      hitoolbox = {
        AppleFnUsageType = "Do Nothing";
      };

      trackpad = {
        Clicking = true;
      };

      universalaccess = {
        mouseDriverCursorSize = 2.0;
      };

      CustomUserPreferences = {
        "org.hammerspoon.Hammerspoon" = {
          MJConfigFile = "~/.config/hammerspoon/init.lua";
        };
      };
    };
  };

  homebrew = {
    enable = true;

    onActivation = {
      autoUpdate = true;
      # enable after almost all appliactions are installed by nix
      # cleanup = "zap";
    };

    casks = [
      "1password"
      "1password-cli"
      "alacritty"
      "alfred"
      "antigravity-cli"
      "appcleaner"
      "aqua"
      "dash"
      "discord"
      "elecom-mouse-util"
      "emacs-app"
      "font-moralerspace"
      "google-chrome"
      "google-japanese-ime"
      "hammerspoon"
      "herdr-app"
      "jordanbaird-ice"
      "karabiner-elements"
      "obsidian"
      "secretive"
      "session-manager-plugin"
      "shottr"
      "slack"
      "visual-studio-code"
      "zed"
      "zen"
    ];

    masApps = {
      flow = 1423210932;
      kindle = 302584613;
      reeder = 6475002485;
      snippety = 1530751461;
      tailscale = 1475387142;
      toggl-track = 1291898086;
    };
  };
}
