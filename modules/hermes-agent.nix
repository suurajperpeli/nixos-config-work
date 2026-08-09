{inputs, ...}:
let
  system = "x86_64-linux";
in {
  flake.nixosModules.hermes-agent = {
    environment.systemPackages = [
      inputs.hermes-agent.packages.${system}.default
    ];
  };
}

