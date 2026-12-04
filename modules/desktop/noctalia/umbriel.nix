{ inputs, ... }:
let
  noctalia = cmd: "spawn noctalia msg ${cmd}";

  # Defining [keybinds] replaces Umbriel's built-in set, so every bind is listed here.
  workspaceBinds = builtins.listToAttrs (
    builtins.concatMap
      (n: [
        {
          name = "Mod+${toString (if n == 10 then 0 else n)}";
          value = "workspace-switch ${toString n}";
        }
        {
          name = "Mod+Shift+${toString (if n == 10 then 0 else n)}";
          value = "window-move-to-workspace ${toString n}";
        }
      ])
      [
        1
        2
        3
        4
        5
        6
        7
        8
        9
        10
      ]
  );
in
{
  flake.modules.homeManager.umbriel = {
    imports = [ inputs.umbriel.homeModules.default ];

    programs.umbriel = {
      enable = true;
      package = null; # installed by programs.umbriel in the noctalia-greeter.nix nixos module
      settings = {
        general = {
          autostart = [ "noctalia" ];
          show_cheatsheet = false;
        };
        appearance = {
          prefer_no_csd = true;
          border_width = 2;
          corner_radius = 8;
          blur = {
            enabled = true;
            passes = 2;
            radius = 5;
            noise = 0.02;
            brightness = 0.9;
            client_requests = false;
          };
          shadow = {
            enabled = true;
            softness = 10;
          };
        };

        colors.border = {
          focused = "#a89984FF";
          unfocused = "#3c3836FF";
        };

        layout = {
          mode = "dwindle";
          gap = 15;
          dwindle.preserve_split = true;
          scrolling.default_extent_fraction = 0.5;
          extent_presets = [
            0.333
            0.5
            0.667
            1.0
          ];
        };

        animation.dim_unfocused = {
          enabled = false;
          #dim = 0.25;
        };

        keybinds = workspaceBinds // {
          # Apps and shell
          "Mod+Return" = {
            action = "spawn ghostty";
            repeat = false;
          };
          "Mod" = noctalia "panel-toggle launcher";
          "Mod+D" = {
            action = noctalia "panel-toggle launcher";
            repeat = false;
          };
          "Mod+S" = noctalia "panel-toggle control-center";
          "Mod+Shift+V" = noctalia "panel-toggle clipboard";
          "Alt+Tab" = noctalia "window-switcher hold";
          "Mod+Shift+S" = noctalia "screenshot-region";
          "Mod+Escape" = noctalia "session lock";
          "Mod+Shift+M" = "session-quit";
          "Mod+Shift+Escape" = {
            action = "shortcuts-inhibit-toggle";
            allow_when_inhibited = true;
            repeat = false;
          };

          # Windows
          "Mod+Shift+Q" = {
            action = "window-close";
            repeat = false;
          };
          "Mod+V" = {
            action = "window-toggle-floating";
            repeat = false;
          };
          "Mod+F" = {
            action = "window-toggle-fullscreen";
            repeat = false;
          };
          "Mod+O" = {
            action = "overview-toggle";
            repeat = false;
          };

          "Mod+H" = "window-focus-or-output-left";
          "Mod+J" = "window-focus-or-output-down";
          "Mod+K" = "window-focus-or-output-up";
          "Mod+L" = "window-focus-or-output-right";
          "Mod+Left" = "window-focus-or-output-left";
          "Mod+Down" = "window-focus-or-output-down";
          "Mod+Up" = "window-focus-or-output-up";
          "Mod+Right" = "window-focus-or-output-right";

          "Mod+Shift+H" = "window-move-or-output-left";
          "Mod+Shift+J" = "window-move-or-output-down";
          "Mod+Shift+K" = "window-move-or-output-up";
          "Mod+Shift+L" = "window-move-or-output-right";
          "Mod+Shift+Left" = "window-move-or-output-left";
          "Mod+Shift+Down" = "window-move-or-output-down";
          "Mod+Shift+Up" = "window-move-or-output-up";
          "Mod+Shift+Right" = "window-move-or-output-right";

          "Mod+R" = "window-cycle-primary-extent";
          "Mod+Shift+R" = "window-cycle-secondary-extent";
          "Mod+Minus" = "window-modify-primary-extent -0.1";
          "Mod+Equal" = "window-modify-primary-extent 0.1";
          "Mod+Shift+Minus" = "window-modify-secondary-extent -0.1";
          "Mod+Shift+Equal" = "window-modify-secondary-extent 0.1";

          "Mod+Comma" = "window-consume-or-expel-left";
          "Mod+Period" = "window-consume-or-expel-right";

          "Mod+Space" = {
            action = "submap layout";
            repeat = false;
          };
          "submap[layout],S" = {
            action = "workspace-set-layout scrolling";
            submap = "reset";
          };
          "submap[layout],D" = {
            action = "workspace-set-layout dwindle";
            submap = "reset";
          };
          "submap[layout],M" = {
            action = "workspace-set-layout master";
            submap = "reset";
          };
          "submap[layout],F" = {
            action = "workspace-set-layout stacking";
            submap = "reset";
          };
          "submap[layout],Escape" = "submap reset";

          # Media keys through Noctalia so its OSD shows
          "XF86AudioRaiseVolume" = {
            action = noctalia "volume-up";
            allow_when_locked = true;
          };
          "XF86AudioLowerVolume" = {
            action = noctalia "volume-down";
            allow_when_locked = true;
          };
          "XF86AudioMute" = {
            action = noctalia "volume-mute";
            allow_when_locked = true;
            repeat = false;
          };
          "XF86AudioPlay" = {
            action = noctalia "media toggle";
            allow_when_locked = true;
            repeat = false;
          };
          "XF86AudioPause" = {
            action = noctalia "media toggle";
            allow_when_locked = true;
            repeat = false;
          };
          "XF86AudioNext" = {
            action = noctalia "media next";
            allow_when_locked = true;
          };
          "XF86AudioPrev" = {
            action = noctalia "media previous";
            allow_when_locked = true;
          };
          "XF86MonBrightnessUp" = {
            action = noctalia "brightness-up";
            allow_when_locked = true;
          };
          "XF86MonBrightnessDown" = {
            action = noctalia "brightness-down";
            allow_when_locked = true;
          };

          "Mod+Slash" = "cheatsheet-toggle";
        };

        window_rule = [
          {
            blur = true;
            blur_optimized = false;
            blur_ignore_alpha = 0.01;
          }
          {
            match.app_id = "^dev.noctalia.Noctalia$";
            default_floating = true;
            default_floating_size_px = {
              width = 1020;
              height = 900;
            };
          }
          {
            match.app_id = "^dev.noctalia.UmbrielSharePicker$";
            default_floating = true;
            default_floating_size_px = {
              width = 1020;
              height = 900;
            };
          }
        ];

        # Layer-surface blur is off by default; this blurs Noctalia's bar, panels, OSD, etc.
        layer_rule = [
          {
            match.namespace = "^noctalia-(bar-[^\"]+|notification|dock|panel|attached-panel|osd)$";
            blur = true;
            blur_ignore_alpha = 0.6;
            blur_optimized = false;
          }
        ];
      };
    };
  };
}
