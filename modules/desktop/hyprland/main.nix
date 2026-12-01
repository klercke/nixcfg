{
  flake.modules.homeManager.hyprland-main =
    { lib, ... }:
    {
      wayland.windowManager.hyprland = {
        enable = true;

        # The package is installed in the noctalia-greeter.nix nixos module
        package = null;
        portalPackage = null;

        # Hyprland 0.57+ only reads hyprland.lua
        configType = "lua";
        xwayland.enable = true;
        systemd.enable = true;

        settings = {
          on = {
            _args = [
              "hyprland.start"
              (lib.generators.mkLuaInline ''
                function()
                  hl.exec_cmd("noctalia")
                end'')
            ];
          };

          config = {
            general = {
              gaps_in = 5;
              gaps_out = 20;

              border_size = 2;

              col = {
                active_border = {
                  colors = [
                    "rgba(fb4934ee)"
                    "rgba(fe8019ee)"
                    "rgba(fabd2fee)"
                    "rgba(83a598ee)"
                    "rgba(d3869bee)"
                  ];
                  angle = 45;
                };
                inactive_border = "rgba(a89984aa)";
              };

              resize_on_border = true;

              allow_tearing = false;

              layout = "dwindle";
            };

            decoration = {
              rounding = 8;
              rounding_power = 4;

              active_opacity = 0.95;
              inactive_opacity = 0.75;

              shadow = {
                enabled = true;
                range = 4;
                render_power = 3;
                color = "rgba(282828ee)";
              };

              blur = {
                enabled = true;
                size = 8;
                passes = 3;
                vibrancy = 0.1696;
              };
            };

            animations = {
              enabled = true;
            };

            dwindle = {
              preserve_split = true;
              force_split = 2;
            };

            master = {
              new_status = "master";
            };

            misc = {
              force_default_wallpaper = 0;
              disable_hyprland_logo = true;
            };
          };
        };
      };
    };
}
