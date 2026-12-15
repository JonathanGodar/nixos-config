{ inputs, ... }:
{
  systems = [ "x86_64-linux" ];
  perSystem =
    {
      system,
      pkgs,
      ...
    }:
    {
      devShells.default = pkgs.mkShell {
        name = "wgman";
        packages = with pkgs; [
          cargo
          rustc
          wireguard-tools
          ragenix
        ];
      };

      packages.default = pkgs.rustPlatform.buildRustPackage (finalAttrs: {
        pname = "wgman";
        version = "1.0.0";

        src = ./.;

        cargoLock = {
          lockFile = ./Cargo.lock;
        };

        meta = {
          description = "A rust project";
        };
      });
    };
}
