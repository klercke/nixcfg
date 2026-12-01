{
  flake.modules.homeManager.thor-umbriel = {
    programs.umbriel.settings.output = {
      # Portrait 1080p to the left, vertically centered against the ultrawide
      DP-2 = {
        mode = "1920x1080@75";
        transform = "90";
        position = [
          0
          0
        ];
      };

      DP-1 = {
        mode = "3440x1440@144";
        position = [
          1080
          240
        ];
      };
    };
  };
}
