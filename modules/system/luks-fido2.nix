{
  flake.modules.nixos.luks-fido2 = {
    # Unlock the root LUKS volume with an enrolled FIDO2 key (YubiKey).
    # The passphrase keyslot stays as a fallback when no key is plugged in.
    boot.initrd.luks.devices.crypted.crypttabExtraOpts = [
      "fido2-device=auto"
      "token-timeout=10"
    ];
  };
}
