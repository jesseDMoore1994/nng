{
  description = "nng";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs";
    utils.url = "github:numtide/flake-utils";
    mbedtls.url = "git+ssh://git@github.com/jesseDMoore1994/mbedtls.git?ref=nix3.6.4&submodules=1";
  };

  outputs = { self, nixpkgs, mbedtls, ... }@inputs: inputs.utils.lib.eachSystem [
    "x86_64-linux" "i686-linux" "aarch64-linux" "x86_64-darwin"
  ] (system: let pkgs = import nixpkgs {
        inherit system;
      };
      nng = pkgs.stdenv.mkDerivation {
        pname = "nng";
        version = "1.11";
        src = ./.;
        nativeBuildInputs = [
          pkgs.cmake
          pkgs.ninja
          mbedtls.defaultPackage.${system}.out
        ];
        buildPhase = ''
          mkdir build
          cd build
          MBEDTLS_ROOT_DIR=${mbedtls.defaultPackage.${system}.out}
          cmake -G Ninja -DNNG_ENABLE_TLS=ON ..
          ninja
        '';
        dontUseCmakeConfigure = true;
        installPhase = ''
          mkdir tmp $out
          DESTDIR=$(realpath tmp) ninja install
          cp -r tmp/var/empty/local/* $out
          pwd
          ls
          cp ../LICENSE.txt $out
        '';
      };
  in rec {
    defaultApp = inputs.utils.lib.mkApp { drv = defaultPackage; };
    defaultPackage = nng;
    devShell = pkgs.mkShell {
      buildInputs = [ pkgs.cmake pkgs.ninja defaultPackage ];
      shellHook = ''
          export LD_LIBRARY_PATH="$LD_LIBRARY_PATH:${defaultPackage.out}/lib"
      '';
    };
  });
}
