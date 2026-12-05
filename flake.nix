{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs =
    { self, ... }@inputs:
    let
      inherit (inputs.nixpkgs) lib;
      inherit (lib) mapAttrs recursiveUpdate;
      inherit (inputs.flake-utils.lib) eachDefaultSystem;
      overlay = import ./default.nix;
    in
    recursiveUpdate
      {
        overlays.default = overlay;
      }
      (
        eachDefaultSystem (
          system:
          let
            pkgs = import inputs.nixpkgs {
              inherit system;
              overlays = [ overlay ];
            };
            supportedPythons = {
              inherit (pkgs.pythonInterpreters)
                python312
                python313
                python314
                ;
              default = pkgs.python3;
            };
            eachPython = f: mapAttrs (_: python: f python) supportedPythons;
          in
          rec {
            packages = eachPython (python: python.pkgs.djangolg);
            checks = packages;
          }
        )
      );
}
