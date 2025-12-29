{
  description = "Build a cargo project";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs =
    {
      nixpkgs,
      flake-utils,
      ...
    }:
    flake-utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = nixpkgs.legacyPackages.${system};
      in
      {
        devShells.default = pkgs.mkShell {
          packages = [
            pkgs.icestorm
            pkgs.haskellPackages.sv2v
            pkgs.yosys
            pkgs.arachne-pnr
            pkgs.just
            pkgs.gnumake
            pkgs.iverilog
            pkgs.verible
            pkgs.cmake

            pkgs.spike
            pkgs.sail-riscv
            pkgs.dtc
            pkgs.pkgsCross.riscv32-embedded.buildPackages.gcc

            pkgs.xxd
            pkgs.hexdiff
          ];
        };
      }
    );
}
