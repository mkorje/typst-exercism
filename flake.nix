{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    systems.url = "github:nix-systems/default";

    treefmt-nix = {
      url = "github:numtide/treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    package-check = {
      url = "github:typst/package-check";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    tytanic = {
      url = "github:mkorje/tytanic";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.systems.follows = "systems";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      systems,
      treefmt-nix,
      package-check,
      tytanic,
    }:
    let
      eachSystem =
        f: nixpkgs.lib.genAttrs (import systems) (system: f (import nixpkgs { inherit system; }));
      treefmtEval = eachSystem (pkgs: treefmt-nix.lib.evalModule pkgs ./treefmt.nix);
      manifest = nixpkgs.lib.importTOML ./typst.toml;
    in
    {
      packages = eachSystem (pkgs: {
        default = pkgs.buildTypstPackage {
          pname = manifest.package.name;
          inherit (manifest.package) version;
          src = pkgs.lib.fileset.toSource {
            root = ./.;
            fileset = pkgs.lib.fileset.unions (map (file: ./${file}) manifest.tool.universe.files);
          };
          typstDeps = [ pkgs.typstPackages.digestify_0_2_0 ];
          meta = {
            inherit (manifest.package) description;
            homepage = manifest.package.repository;
            license = pkgs.lib.getLicenseFromSpdxId manifest.package.license;
          };
        };
      });

      devShells = eachSystem (pkgs: {
        default = pkgs.mkShell {
          packages = [
            pkgs.typst
            tytanic.packages.${pkgs.stdenv.hostPlatform.system}.default
          ];
          TYPST_FEATURES = "bundle,html";
        };
      });

      formatter = eachSystem (pkgs: treefmtEval.${pkgs.stdenv.hostPlatform.system}.config.build.wrapper);

      checks = eachSystem (pkgs: {
        formatting = treefmtEval.${pkgs.stdenv.hostPlatform.system}.config.build.check self;

        package = pkgs.runCommand "package-check" { } ''
          ${package-check.packages.${pkgs.stdenv.hostPlatform.system}.default}/bin/typst-package-check check \
            --offline \
            --package-path ${
              pkgs.typst.withPackages (_: [ self.packages.${pkgs.stdenv.hostPlatform.system}.default ])
            }/lib/typst/packages \
            @preview/${manifest.package.name}:${manifest.package.version}
          touch $out
        '';

        tests = pkgs.runCommand "tytanic" { } ''
          ${pkgs.lib.getExe tytanic.packages.${pkgs.stdenv.hostPlatform.system}.default} run \
            --root ${self} \
            --no-export-ephemeral \
            --warnings promote \
            --package-cache-path ${pkgs.typst.withPackages (p: [ p.digestify_0_2_0 ])}/lib/typst/packages
          touch $out
        '';
      });
    };
}
