{
  flake.modules.homeManager.mime-apps =
    { lib, ... }:
    let
      videoTypes = [
        "video/mp4"
        "video/mpeg"
        "video/ogg"
        "video/quicktime"
        "video/webm"
        "video/x-flv"
        "video/x-matroska"
        "video/x-msvideo"
      ];
      imageTypes = [
        "image/bmp"
        "image/gif"
        "image/jpeg"
        "image/png"
        "image/svg+xml"
        "image/tiff"
        "image/webp"
      ];
    in
    {
      xdg.configFile."mimeapps.list".force = true;

      xdg.mimeApps = {
        enable = true;
        defaultApplications = {
          "x-scheme-handler/mailto" = [ "thunderbird-handler.desktop" ];
          "message/rfc822" = [ "thunderbird-handler.desktop" ];

          "text/html" = [ "firefox.desktop" ];
          "x-scheme-handler/http" = [ "firefox.desktop" ];
          "x-scheme-handler/https" = [ "firefox.desktop" ];
          "x-scheme-handler/about" = [ "firefox.desktop" ];
          "x-scheme-handler/unknown" = [ "firefox.desktop" ];

          "application/pdf" = [ "org.kde.okular.desktop" ];
        }
        // lib.genAttrs videoTypes (_: [ "mpv.desktop" ])
        // lib.genAttrs imageTypes (_: [ "imv.desktop" ]);
      };
    };
}
