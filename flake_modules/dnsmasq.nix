{
  flake.modules.nixos.dnsmasq = {
    services.dnsmasq = {
      enable = true;

      settings = {
        listen-address = [
          "127.0.0.1"
          "192.168.1.32"
        ];
        bind-interfaces = true;

        no-resolv = true;
        server = [
          "1.1.1.1"
          "9.9.9.9"
        ];

        address = [
          "/wg.ngodag.com/192.168.1.32"
        ];
      };
    };

    networking.firewall = {
      allowedUDPPorts = [ 53 ];
      allowedTCPPorts = [ 53 ];
    };
  };
}
