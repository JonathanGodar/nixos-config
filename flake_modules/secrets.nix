{ self, lib, ... }:
let
  inherit (lib) types;
in
{
  options = {
    flake.meta.secret_rules = lib.mkOption {
      description = "Secret rules for agenix .age files (i.e mapping file -> recipient(s))";
      type = types.attrsOf (
        types.submodule {
          options = {
            publicKeys = lib.mkOption {
              description = "List of recipients of file";
              type = types.listOf types.str;
            };
          };
        }
      );
    };
  };

  # secret_rules is equivalent
  config.flake = {
    modules.nixos.agenix_module = {
      age.secrets = builtins.listToAttrs (
        builtins.map (secret_path: {
          # I should really fix this so that i instead specify only the secret name in secret_rules and then add in the things, instead of removing them here.
          name = lib.removeSuffix ".age" (
            builtins.substring (builtins.stringLength "secrets/") (-1) secret_path
          );
          value = {
            file = ./.. + "/${secret_path}";
            enable = lib.mkDefault false;
          };
        }) (builtins.attrNames self.meta.secret_rules)
      );
    };

    meta.secret_rules =
      let
        workstations = with self.meta.hosts; [
          faccun.publicKey
          wax9.publicKey
        ];

        servers = with self.meta.hosts; [
          rpi4.publicKey
        ];

        all = workstations ++ servers;
      in
      {

        # builtins.map self;
        # "secrets/wg_faccun_pk.age".publicKeys = [
        #   self.meta.hosts.faccun.publicKey
        #   # "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIHqMWOx4ppGP0zcHVJXuMxw+GN804CzvzXHftA91/AF7"
        # ];

        "secrets/namecheap_ddns_token.age".publicKeys = servers;
        "secrets/ntfy_password.age".publicKeys = all;
        "secrets/mullvad_account.age".publicKeys = workstations;
      }
      // builtins.listToAttrs (
        map (x: {
          name = "secrets/wg_${x}_pk.age";
          value = {
            publicKeys = [ self.meta.hosts.${x}.publicKey ];
          };
        }) (builtins.attrNames self.meta.hosts)
      ); # // (

  };
}
