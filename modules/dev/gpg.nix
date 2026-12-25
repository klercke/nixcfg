{
  flake.modules.nixos.yubikey =
    { pkgs, ... }:

    {
      services.pcscd.enable = true;

      environment.systemPackages = with pkgs; [
        gnupg
        pinentry-curses
      ];

      security.pam.u2f = {
        enable = true;
        control = "sufficient";
        settings = {
          cue = true;
          origin = "pam://protonet";
        };
      };
    };

  flake.modules.homeManager.gpg =
    { pkgs, ... }:
    {
      home.packages = with pkgs; [
        pinentry-qt
      ];

      # Tools never start a standalone agent; systemd socket activation does that.
      # On thor this keeps a local agent from taking the socket forwarded from freyr.
      home.file.".gnupg/common.conf".text = ''
        no-autostart
      '';

      programs.gpg = {
        enable = true;
        scdaemonSettings = {
          disable-ccid = true;
        };
        settings = {
          no-autostart = true;
        };
      };

      services.gpg-agent = {
        enable = true;
        defaultCacheTtl = 60;
        maxCacheTtl = 120;
        enableExtraSocket = true;
        pinentry = {
          package = pkgs.pinentry-qt;
          program = "pinentry-qt";
        };
      };
    };
}
