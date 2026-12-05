{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs =
    { self, ... }@inputs:
    let
      inherit (inputs.nixpkgs) lib;
      inherit (lib) recursiveUpdate;
      inherit (inputs.flake-utils.lib) eachSystem system;
      supportedSystems = with system; [
        x86_64-linux
      ];
      overlay = import ./default.nix;
    in
    recursiveUpdate
      {
        overlays.default = overlay;
      }
      (
        eachSystem supportedSystems (
          system:
          let
            pkgs = import inputs.nixpkgs {
              inherit system;
              overlays = [ overlay ];
            };
          in
          rec {
            packages.default = pkgs.python3Packages.djangolg;
            checks = packages;
          }
        )
      );
}
