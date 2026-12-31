{
  description = "nng";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs";
    utils.url = "github:numtide/flake-utils";
    mbedtls.url = "git+ssh://git@github.com/jesseDMoore1994/mbedtls?ref=nix430&submodules=1";
  };

  outputs = { self, nixpkgs, mbedtls, ... }@inputs: inputs.utils.lib.eachSystem [
    "x86_64-linux" "i686-linux" "aarch64-linux" "x86_64-darwin"
  ] (system: let pkgs = import nixpkgs {
        inherit system;
      };
      nng = pkgs.stdenv.mkDerivation {
        pname = "nng";
        version = "2.0.0";
        src = ./.;
        nativeBuildInputs = [
          pkgs.cmake
          pkgs.ninja
          mbedtls.defaultPackage.${system}.out
        ];
        propagatedBuildInputs = [
          mbedtls.defaultPackage.${system}.out
        ];

        cmakeFlags = [
          "-G Ninja"
          "-DNNG_ENABLE_TLS=ON"
        ];
        # buildPhase = ''
        #   mkdir build
        #   cd build
        #   MBEDTLS_ROOT_DIR=${mbedtls.defaultPackage.${system}.out}
        #   cmake -G Ninja -DNNG_ENABLE_TLS=ON ..
        #   ninja
        # '';
        # dontUseCmakeConfigure = true;
        # installPhase = ''
        #   mkdir tmp $out
        #   DESTDIR=$(realpath tmp) ninja install
        #   cp -r tmp/var/empty/local/* $out
        # '';
      };
  in rec {
    packages.nng = nng;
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
