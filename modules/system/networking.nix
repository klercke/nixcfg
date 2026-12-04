{
  flake.modules.nixos.networking = {
    networking.networkmanager.enable = true;

    # Fail over to secondary DNS in 1 second
    networking.resolvconf.extraOptions = [
      "timeout:1"
      "attempts:1"
    ];
  };
}
