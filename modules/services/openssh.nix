{ inputs, ... }:
{
  # Remote shell over NetBird only.
  flake.modules.nixos.openssh = {
    services.openssh = {
      enable = true;
      openFirewall = false;

      settings = {
        PermitRootLogin = "no";
        PasswordAuthentication = false;
        KbdInteractiveAuthentication = false;
        AllowUsers = [ "d0c" ];
        StreamLocalBindUnlink = "yes";
      };
    };

    # Port 22 stays closed on every interface except the NetBird tunnel.
    networking.firewall.interfaces.wt0.allowedTCPPorts = [ 22 ];

    users.users.d0c.openssh.authorizedKeys.keyFiles = [ "${inputs.hlac}/keys/d0c.pub" ];
  };
}
