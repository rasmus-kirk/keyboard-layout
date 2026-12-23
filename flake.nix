{
  description = "My keyboard layout.";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
  inputs.klfc.url = "github:rasmus-kirk/klfc";
  inputs.klfc.inputs.nixpkgs.follows = "nixpkgs";

  outputs = {
    self,
    nixpkgs,
    klfc,
    ...
  }: let
    supportedSystems = ["x86_64-linux" "aarch64-linux" "x86_64-darwin" "aarch64-darwin"];
    forAllSystems = f:
      nixpkgs.lib.genAttrs supportedSystems (system:
        f {
          pkgs = import nixpkgs {inherit system;};
        });
  in {
    nixosModules.default = import ./module.nix self;

    formatter = forAllSystems ({pkgs}: pkgs.alejandra);

    packages = forAllSystems ({pkgs}: let
      klfcPkg = klfc.packages.${pkgs.stdenv.hostPlatform.system}.default;
      rk = pkgs.stdenv.mkDerivation rec {
        name = "rk";
        src = ./.;
        buildInputs = [ klfcPkg ];
        phases = ["unpackPhase" "buildPhase"];
        buildPhase = ''
          mkdir -p $out
          ${pkgs.lib.getExe klfcPkg} --from-json ${./rk.json} --xkb "$out"

          # Make a wrapper script, so we can run `nix run`
          mkdir $out/bin
          echo -e "#!/usr/bin/env bash\ncd $out; ./install-system.sh" > "$out/bin/${name}"
          chmod 555 $out/bin/${name}
        '';
      };
      zi = pkgs.stdenv.mkDerivation rec {
        name = "zi";
        src = ./.;
        buildInputs = [ klfcPkg ];
        phases = ["unpackPhase" "buildPhase"];
        buildPhase = ''
          mkdir -p $out
          ${pkgs.lib.getExe klfcPkg} --from-json ${./zi.json} --xkb "$out"

          # Make a wrapper script, so we can run `nix run`
          mkdir $out/bin
          echo -e "#!/usr/bin/env bash\ncd $out; ./install-system.sh" > "$out/bin/${name}"
          chmod 555 $out/bin/${name}
        '';
      };
      lh = pkgs.stdenv.mkDerivation rec {
        name = "lh";
        src = ./.;
        buildInputs = [ klfcPkg ];
        phases = ["unpackPhase" "buildPhase"];
        buildPhase = ''
          mkdir -p $out
          ${pkgs.lib.getExe klfcPkg} --from-json ${./lh.json} --xkb "$out"

          # Make a wrapper script, so we can run `nix run`
          mkdir $out/bin
          echo -e "#!/usr/bin/env bash\ncd $out; ./install-system.sh" > "$out/bin/${name}"
          chmod 555 $out/bin/${name}
        '';
      };
      in {
        inherit rk zi lh;
        default = rk;
      });
  };
}
