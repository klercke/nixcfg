{ inputs, ... }:
let
  unstableOverlay = _: prev: {
    unstable = import inputs.nixpkgs-unstable {
      inherit (prev.stdenv.hostPlatform) system;
      inherit (prev) config;
    };
  };
in
{
  flake.modules.nixos.unstable = {
    nixpkgs.overlays = [ unstableOverlay ];

    home-manager.sharedModules = [
      {
        nixpkgs.overlays = [ unstableOverlay ];
      }
    ];
  };
}
