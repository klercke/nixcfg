{
  flake.modules.nixos.rootless-podman = { pkgs, ... }: {
    virtualisation = {
      podman = {
        enable = true;
        dockerCompat = true;
        defaultNetwork.settings.dns_enabled = true;
      };
      containers.containersConf.settings.engine.compose_warning_logs = false;
    };

    environment.systemPackages = [ pkgs.docker-compose ];

    # Point docker-compatible tools at the rootless podman socket.
    environment.extraInit = ''
      if [ -z "$DOCKER_HOST" -a -n "$XDG_RUNTIME_DIR" ]; then
        export DOCKER_HOST="unix://$XDG_RUNTIME_DIR/podman/podman.sock"
      fi
    '';
  };
}
