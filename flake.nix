{
  description = "nng";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs";
    utils.url = "github:numtide/flake-utils";
  };

  outputs = { self, nixpkgs, ... }@inputs: inputs.utils.lib.eachSystem [
    "x86_64-linux" "i686-linux" "aarch64-linux" "x86_64-darwin"
  ] (system: let pkgs = import nixpkgs {
        inherit system;
      };
      protobuf-c = pkgs.stdenv.mkDerivation {
        pname = "protobuf-c";
        version = "1.5.2";
        src = ./.;
        nativeBuildInputs = [
          pkgs.cmake
          pkgs.protobuf
        ];

        cmakeFlags = [
          "-DCMAKE_INSTALL_BINDIR=bin"
          "-DCMAKE_INSTALL_LIBDIR=lib"
          "-DCMAKE_INSTALL_INCLUDEDIR=include"
        ];

        cmakeDir = "../build-cmake";
      };
  in rec {
    defaultApp = inputs.utils.lib.mkApp { drv = defaultPackage; };
    defaultPackage = protobuf-c;
    devShell = pkgs.mkShell {
      buildInputs = [ pkgs.cmake pkgs.ninja defaultPackage ];
      shellHook = ''
          export LD_LIBRARY_PATH="$LD_LIBRARY_PATH:${defaultPackage.out}/lib"
      '';
    };
  });
}
