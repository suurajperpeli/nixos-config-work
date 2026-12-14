{
  description = "Flake for LIT workstation";

  inputs = {
    nixpkgsStable.url = "nixpkgs/nixos-26.11";
    nixpkgsUnstable.url = "nixpkgs/nixos-unstable";
    flake-parts.url = "github:hercules-ci/flake-parts";

    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgsStable";
    };

    hermes-agent.url = "github:NousResearch/hermes-agent";
    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgsStable";
    };

    auto-cpufreq = {
      url = "github:AdnanHodzic/auto-cpufreq";
      inputs.nixpkgs.follows = "nixpkgsStable";
    };

    nix-flatpak.url = "github:gmodena/nix-flatpak";

  };

  outputs =
  inputs @ { self, flake-parts, nixpkgsStable, nixpkgsUnstable, ... }:
    flake-parts.lib.mkFlake { inherit inputs; }
    {
      imports = [
        ./nixos.nix
        ./modules/zen-browser.nix
        ./modules/openwhispr.nix
# 	./modules/sops.nix
      ];
    };

}
