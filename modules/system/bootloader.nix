{
  flake.modules.nixos.bootloader = {
    boot.loader = {
      systemd-boot = {
        enable = true;
        memtest86.enable = true;
        configurationLimit = 15;
      };
      efi.canTouchEfiVariables = true;
    };
  };
}
