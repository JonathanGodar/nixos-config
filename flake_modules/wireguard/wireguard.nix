{ self, lib, ... }:
let
  inherit (self) meta;
in
{
  flake.modules.nixos =
    let
      wg_network = builtins.fromJSON ./wg_network.json;
    in
    {
      wireguard =
        { config, ... }:
        let
          hostName = config.networking.hostName;
          isHub = false;
        in
        {
          age.secrets."wg_${hostName}_pk".enable = true;

          # age.secrets."wg_wax9_pk.age".enable = true;

        }
        // lib.mkIf;

      # wireguard_server =
      #   { config, ... }:
      #   let
      #     hostName = config.networking.hostName;
      #   in
      #   {
      #     # TODO set netowrking refresh thing so that the dns name resolution is periodically updated!
      #     # Set this in laptop and desktop config!
      #     # dynamicEndpointRefreshSeconds = 20;
      #     age.secrets."wg_${hostName}_pk".file = ../../secrets/wg_${hostName}_pk.age;
      #
      #     networking.wireguard = {
      #       interfaces.wg0 = {
      #         ips = [ "10.100.0.1/24" ]; # Have last byte for subnet
      #         privateKeyFile = config.age.secrets."wg_${hostName}_pk".path;
      #         listenPort = 1235;
      #
      #         peers = [
      #           {
      #             publicKey = meta.hosts.faccun.wgPublicKey;
      #             allowedIPs = [ "10.100.0.2/32" ];
      #           }
      #           {
      #             publicKey = meta.hosts.wax9.wgPublicKey;
      #             allowedIPs = [ "10.100.0.3/32" ];
      #           }
      #         ];
      #       };
      #     };
      #
      #     networking.firewall.allowedUDPPorts = [
      #       32232
      #       1234
      #     ];
      #     networking.firewall.allowedTCPPorts = [
      #       32232
      #       1234
      #     ];
      #
      #     # boot.kernel.sysctl."net.ipv4.conf.all.rp_filter" = 2; # loose
      #     # networking.firewall.checkReversePath = "loose";
      #     #
      #     # networking.firewall.trustedInterfaces = [
      #     #   "wg0"
      #     # ];
      #
      #   };
      #
      # wireguard_client =
      #   { config, ... }:
      #   let
      #     hostName = config.networking.hostName;
      #   in
      #   {
      #     age.secrets."wg_${hostName}_pk".file = ../../secrets/wg_${hostName}_pk.age;
      #     # networking.firewall.checkReversePath = false; # "none";
      #     # boot.kernel.sysctl."net.ipv4.conf.all.rp_filter" = 2; # loose
      #
      #     networking.wireguard = {
      #       interfaces.wg0 = {
      #         ips = [ "${meta.hosts.${hostName}.wgIp}/24" ];
      #         privateKeyFile = config.age.secrets."wg_${hostName}_pk".path;
      #
      #         peers = [
      #           {
      #             publicKey = meta.hosts.rpi4.wgPublicKey;
      #
      #             allowedIPs = [
      #               "10.100.0.0/24"
      #             ];
      #
      #             endpoint = "${meta.homeNetworkUrl}:1235";
      #             # The wg. is so that we can set up a split dns because my router did not want to handle the vpn when both devices was on the same lan
      #             # therefore I had to setup a DNS server which my router points which resolves wg.<home> to the LAN ip of the peer. Its not 02:40, but totally worth it if it is working correctly.
      #             persistentKeepalive = 10;
      #           }
      #         ];
      #       };
      #     };
      #
      #     # networking.firewall.allowedUDPPorts = [
      #     #   1234
      #     # ];
      #     # networking.firewall.allowedTCPPorts = [
      #     #   1234
      #     # ];
      #   };

    };
}
