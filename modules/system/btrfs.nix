{
  flake.modules.nixos.btrfs = {
    services.btrfs.autoScrub = {
      enable = true;
      interval = "monthly";
      fileSystems = [ "/" ];
    };

    # Hourly read-only snapshots of /home.
    # Nested subvolumes are not included, so convert churny directories to subvolumes to exclude them.
    services.btrbk.instances.btrbk = {
      onCalendar = "hourly";
      settings = {
        timestamp_format = "long";
        snapshot_preserve_min = "2h";
        snapshot_preserve = "24h 7d 4w";
        snapshot_dir = "/home/.snapshots";
        subvolume = "/home";
      };
    };

    # btrbk does not create its snapshot directory, also include rules for manually-moved subvolumes
    systemd.tmpfiles.rules = [
      "d /home/.snapshots 0755 root root - -"
      "v /home/d0c/.local/share/Steam 0755 d0c users - -"
      "v /home/d0c/Downloads 0755 d0c users - -"
      "v /home/d0c/.cache 0700 d0c users - -"
      "v /home/d0c/.local/share/docker 0700 d0c users - -"
      "v /home/d0c/.local/share/containers 0700 d0c users - -"
    ];

  };
}
