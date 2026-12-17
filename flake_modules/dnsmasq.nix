{ self, ... }:
let
  inherit (self) meta;
in
{
  flake.modules.nixos.dnsmasq = {
    services.dnsmasq = {
      enable = true;

      settings = {
        listen-address = [
          "127.0.0.1"
          "192.168.1.32"
          "10.123.1.32"
        ];
        bind-interfaces = true;

        no-resolv = true;
        server = [
          "1.1.1.1"
          "9.9.9.9"
        ];

        address = [
          # TODO fix so that this is not hard coded
          # "/${meta.homeNetworkUrl}/10.123.1.32"
          "/immich.${meta.homeNetworkUrl}/10.123.1.32"
          "/pass.${meta.homeNetworkUrl}/10.123.1.32"
        ];
      };
    };

    networking.firewall = {
      allowedUDPPorts = [ 53 ];
      allowedTCPPorts = [ 53 ];
    };
  };
}
