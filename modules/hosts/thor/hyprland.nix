{
  flake.modules.homeManager.thor-hyprland = {
    wayland.windowManager.hyprland.settings = {
      monitor = [
        {
          output = "DP-1";
          mode = "highrr";
          position = "0x0";
          scale = "auto";
        }
        {
          output = "DP-2";
          mode = "preferred";
          position = "auto-center-left";
          scale = "auto";
          transform = 1;
        }
      ];
    };
  };
}
