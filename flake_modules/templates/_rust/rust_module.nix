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
        name = "Rust Project";
        packages = with pkgs; [
          cargo
          rustc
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
          description = "Lorem ipsum";
        };
      });
    };
}
