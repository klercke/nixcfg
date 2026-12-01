{
  flake.modules.homeManager.freyr-hyprland = {
    wayland.windowManager.hyprland.settings = {
      monitor = {
        output = "";
        mode = "1920x1080@60";
        position = "auto";
        scale = "1";
      };

      config.input = {
        kb_layout = "us";
        kb_variant = "colemak";
      };
    };
  };
}
