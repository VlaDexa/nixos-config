{ inputs, ... }:
{
  flake-file.inputs.plasma-manager = {
    url = "github:nix-community/plasma-manager";
    inputs.nixpkgs.follows = "nixpkgs";
    inputs.home-manager.follows = "home-manager";
  };

  den.aspects.vladexa.homeManager = { config, lib, ... }: {
    imports = [ inputs.plasma-manager.homeModules.plasma-manager ];

    programs = {
      plasma = {
        enable = true;
        overrideConfig = true;

        spectacle.shortcuts.captureRectangularRegion = "Meta+Shift+S";
        configFile = {
          kdeglobals.General = {
            BrowserApplication = {
              value = "chromium-browser.desktop";
              shellExpand = true;
            };
          };
          spectaclerc.General = {
            clipboardGroup = "PostScreenshotCopyImage";
          };
          plasmashellrc = lib.mkIf config.programs.yt-dlp.enable {
            Action_0 = {
              Automatic = true;
              Description = "Plays the youtube/twitch video";
              "Number of commands" = 1;
              Regexp = "^http.+(youtu|twitch)";
            };
            "Action_0\\/Command_0" = {
              Commandline = {
                value = "mpv --script-opts=ytdl_hook-try_ytdl_first=yes %s";
                shellExpand = true;
              };
              Description = "Opens mpv";
              Enabled = true;
              Icon = "mpv";
              Output = 0;
            };
            General = {
              "Number of Actions" = 1;
            };
            EditActionDialog = {
              ColumnState = {
                value = "AAAA/wAAAAAAAAABAAAAAQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAgQAAAADAAEAAQAAAAAAAAAAAAAAAGT/////AAAAAQAAAAAAAAADAAAAZAAAAAEAAAAAAAAAZAAAAAEAAAAAAAABPAAAAAEAAAAAAAAD6AAAAABkAAAAAAAAAAAAAAAAAAAAAQ==";
                escapeValue = false;
              };
            };
          };
        };

        input.keyboard = {
          layouts = [
            { layout = "us"; }
            { layout = "ru"; }
          ];
          numlockOnStartup = "on";
          options = [ "compose:ralt" ];
        };

        session.sessionRestore.restoreOpenApplicationsOnLogin = "whenSessionWasManuallySaved";

        shortcuts = {
          "services/kitty.desktop" = {
            "_launch" = "Ctrl+Alt+T";
          };
          "KDE Keyboard Layout Switcher"."Switch to Next Keyboard Layout" = "Alt+Shift";
        };

        workspace = {
          theme = "default";
          colorScheme = "KlassyDark";
          windowDecorations = {
            library = "org.kde.klassy";
            theme = "Klassy";
          };
        };

        panels = [
          {
            location = "bottom";
            widgets = [
              "org.kde.plasma.kickoff"
              "org.kde.plasma.pager"
              {
                iconTasks = {
                  launchers = [
                    "applications:systemsettings.desktop"
                    "applications:org.kde.dolphin.desktop"
                    "preferred://browser"
                  ];
                };
              }
              "org.kde.plasma.marginsseparator"
              "org.kde.plasma.systemtray"
              {
                name = "org.kde.plasma.weather";
                config = {
                  WeatherStation.source = "bbcukmet|weather|Maribor, Slovenia, SI|3195506";
                  Units = {
                    pressureUnit = 5008;
                    speedUnit = 9000;
                    temperatureUnit = 6001;
                    visibilityUnit = 2007;
                  };
                };
              }
              { digitalClock.time.showSeconds = "always"; }
              "org.kde.plasma.showdesktop"
            ];
          }
        ];
      };
    };
  };
}
