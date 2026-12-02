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
        name = "wowcool";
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
        # cargoHash = "sha256-9atn5qyBDy4P6iUoHFhg+TV6Ur71fiah4oTJbBMeEy4=";

        meta = {
          description = "Fast line-oriented regex search tool, similar to ag and ack";
          homepage = "https://github.com/BurntSushi/ripgrep";
          # license = lib.licenses.unlicense;
          maintainers = [ ];
        };

      });
    };
}
