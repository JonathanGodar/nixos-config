{ config, ... }:
let
  inherit (config.flake) meta;
in
{
  flake = {
    meta.services.immich.url = "immich.${meta.homeNetworkUrl}";

    modules.nixos.immich = { config, ... }: {
      services.immich = {
        enable = true;
        machine-learning.enable = false;
      };

      services.caddy.virtualHosts = {
        ${meta.services.immich.url} = {
          extraConfig = ''
            @external not remote_ip 10.100.0.1/24
            abort @external

            reverse_proxy [::1]:${toString config.services.immich.port}
          '';
        };
      };
    };
  };
}
