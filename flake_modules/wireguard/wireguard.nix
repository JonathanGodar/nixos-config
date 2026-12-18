{ self, lib, ... }:
let
  inherit (self) meta;
in
{
  flake.modules.nixos =
    let
      wg_network = builtins.fromJSON (builtins.readFile ./wg_network.json);
    in
    {
      wireguard =
        {
          config,
          pkgs,
          lib,
          ...
        }:
        let
          hostName = config.networking.hostName;
          hostCfg = wg_network.${hostName};
          hub = lib.findFirst (x: x.public_endpoint != null) null (builtins.attrValues wg_network);
          isHub = hostCfg.public_endpoint != null;
        in
        {
          age.secrets."wg_${hostName}_pk".enable = true;

          networking.wireguard = {
            interfaces.wg0 = {
              ips = [ "${hostCfg.host_ip}/24" ]; # Have last byte for subnet
              privateKeyFile = config.age.secrets."wg_${hostName}_pk".path;
              listenPort = lib.mkIf (hostCfg.public_endpoint != null) hostCfg.public_endpoint.port;

              peers = builtins.map (x: {
                publicKey = x.public_key;
                allowedIPs = [ "${x.host_ip}/32" ];
                endpoint = lib.mkIf (
                  x.public_endpoint != null
                ) "${x.public_endpoint.domain}:${builtins.toString x.public_endpoint.port}";
              }) (lib.attrValues wg_network);
            };
          };

          # https://noogle.dev/f/lib/mapAttrs%27/
          networking.hosts = lib.mapAttrs' (
            hostName: hostCfg: lib.nameValuePair hostCfg.host_ip [ hostName ]
          ) wg_network;

          networking.firewall.allowedUDPPorts = lib.mkIf isHub [
            hostCfg.public_endpoint.port
          ];

          networking.nat = lib.mkIf (config.networking.hostName == "rpi4") {
            enable = true;
            enableIPv6 = true;
            externalInterface = "end0";
            internalInterfaces = [ "wg0" ];
          };
        };

      wireguard_server =
        { config, ... }:
        let
          hostName = config.networking.hostName;
        in
        {
          # TODO set netowrking refresh thing so that the dns name resolution is periodically updated!
          # Set this in laptop and desktop config!
          # dynamicEndpointRefreshSeconds = 20;
          age.secrets."wg_${hostName}_pk".file = ../../secrets/wg_${hostName}_pk.age;

          networking.wireguard = {
            interfaces.wg0 = {
              ips = [ "10.100.0.1/24" ]; # Have last byte for subnet
              privateKeyFile = config.age.secrets."wg_${hostName}_pk".path;
              listenPort = 1235;

              peers = [
                {
                  publicKey = meta.hosts.faccun.wgPublicKey;
                  allowedIPs = [ "10.100.0.2/32" ];
                }
                {
                  publicKey = meta.hosts.wax9.wgPublicKey;
                  allowedIPs = [ "10.100.0.3/32" ];
                }
              ];
            };
          };

          networking.firewall.allowedUDPPorts = [
            32232
            1234
          ];
          networking.firewall.allowedTCPPorts = [
            32232
            1234
          ];

          # boot.kernel.sysctl."net.ipv4.conf.all.rp_filter" = 2; # loose
          # networking.firewall.checkReversePath = "loose";
          #
          # networking.firewall.trustedInterfaces = [
          #   "wg0"
          # ];

        };

      wireguard_client =
        { config, pkgs, ... }:
        let
          hostName = config.networking.hostName;
          hub = lib.findFirst (x: x.public_endpoint != null) null (builtins.attrValues wg_network);
        in
        {
          # age.secrets."wg_${hostName}_pk".enable = true;
          # networking.firewall.checkReversePath = false; # "none";

          # environment.systemPackages = [
          #   pkgs.cowsay
          # ];

          networking.wireguard = {
            interfaces.wg0 = {
              ips = [ "${meta.hosts.${hostName}.wgIp}/24" ];
              privateKeyFile = config.age.secrets."wg_${hostName}_pk".path;

              peers = [
                {
                  publicKey = meta.hosts.rpi4.wgPublicKey;

                  allowedIPs = [
                    "${hub.host_ip}/24"
                    # "10.123.1.0/24"
                  ];

                  endpoint = "${hub.public_endpoint.domain}:${builtins.toString hub.public_endpoint.port}";
                }
              ];
            };
          };
        };
    };
}
