{
  description = "Claude Code configuration - skills, commands, and agents";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    flake-parts.url = "github:hercules-ci/flake-parts";
    systems.url = "github:nix-systems/default-linux";
  };

  outputs = inputs @ {flake-parts, ...}:
    flake-parts.lib.mkFlake {inherit inputs;} {
      systems = import inputs.systems;
      imports = [
        ./nix/packages.nix
        ./nix/overlays.nix
        ./nix/checks.nix
        ./nix/formatter.nix
      ];
    };
}
