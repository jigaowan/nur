{
  description = "My personal NUR repository";
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
  inputs.rex.url = "https://pkgs.superlogical.com/rex/nix/stable.tar.gz";
  inputs.rex.inputs.nixpkgs.follows = "nixpkgs";
  outputs = { self, nixpkgs, rex }:
    let
      systems = [
        "x86_64-linux"
        "x86_64-darwin"
        "aarch64-linux"
        "aarch64-darwin"
      ];
      forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f system);
    in
    {
      legacyPackages = forAllSystems (system: (import ./default.nix {
        pkgs = import nixpkgs { inherit system; };
      }) // nixpkgs.lib.optionalAttrs (nixpkgs.lib.hasSuffix "-linux" system) {
        rex-server = rex.packages.${system}.rex;
      });
      packages = forAllSystems (system: builtins.removeAttrs self.legacyPackages.${system} [
        "lib" "modules" "overlays" "sources"
      ]);
      nixosModules = {
        default = {
          imports = [ ./modules rex.nixosModules.default ];
          nixpkgs.overlays = [
            (final: prev: {
              rex-server = rex.packages.${final.stdenv.hostPlatform.system}.rex;
            })
          ];
        };
        rex = rex.nixosModules.default;
        agy-remote-control = ./modules/agy-remote-control;
        pod-hub = ./modules/pod-hub;
      };
      darwinModules = {
        default = ./darwin;
        agy-remote-control = ./darwin/agy-remote-control;
        caddy = ./darwin/caddy;
        cloudflare-dynamic-dns = ./darwin/cloudflare-dynamic-dns;
        lego-acme = ./darwin/lego-acme;
        pod-hub = ./darwin/pod-hub;
      };
      overlays.default = nixpkgs.lib.composeExtensions (import ./overlay.nix) (final: prev: {
          rex-server = rex.packages.${final.stdenv.hostPlatform.system}.rex;
        });
    };
}
