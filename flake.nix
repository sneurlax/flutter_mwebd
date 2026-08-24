{
  description = "Reproducible native builds for flutter_mwebd";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    mwebd-wrapper = {
      url = "git+https://github.com/cypherstack/mwebd-wrapper?rev=8556b286868556306bcaf887a9b96433471be520";
      flake = false;
    };
  };

  outputs = { self, nixpkgs, mwebd-wrapper }:
    let
      supportedSystems = [ "x86_64-linux" "aarch64-linux" ];
      forAllSystems = nixpkgs.lib.genAttrs supportedSystems;
    in {
      packages = forAllSystems (system:
        let
          pkgs = import nixpkgs { inherit system; };
        in {
          libmwebd = pkgs.buildGoModule {
            pname = "libmwebd";
            version = "8556b286868556306bcaf887a9b96433471be520";
            src = mwebd-wrapper;
            # Preserve C headers and sources from Go module archives. The
            # default `go mod vendor` path omits files needed by secp256k1.
            proxyVendor = true;
            doCheck = false;
            vendorHash = "sha256-LXuTA20Nk6rC0uFM/BD9qtobdPRhnOU1/HPA21zDyyQ=";

            env.CGO_ENABLED = "1";
            subPackages = [ "." ];

            buildPhase = ''
              runHook preBuild
              go build \
                -trimpath \
                -buildvcs=false \
                -ldflags=-buildid= \
                -buildmode=c-shared \
                -o libmwebd.so \
                .
              runHook postBuild
            '';

            installPhase = ''
              runHook preInstall
              install -Dm755 libmwebd.so "$out/lib/libmwebd.so"
              install -Dm644 libmwebd.h "$out/include/libmwebd.h"
              runHook postInstall
            '';

            # Do not rewrite the artifact after the deterministic Go link.
            dontFixup = true;
          };

          default = self.packages.${system}.libmwebd;
        });

      checks = forAllSystems (system: {
        inherit (self.packages.${system}) libmwebd;
      });
    };
}
