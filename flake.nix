{
  description = "My Nix Configuration";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.11";
    nixpkgs-unstable.url = "github:nixos/nixpkgs/nixos-unstable";

    nix-darwin.url = "github:nix-darwin/nix-darwin/nix-darwin-26.11";
    nix-darwin.inputs.nixpkgs.follows = "nixpkgs";

    home-manager.url = "github:nix-community/home-manager/release-26.11";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";

    flake-parts.url = "github:hercules-ci/flake-parts";
    flake-parts.inputs.nixpkgs-lib.follows = "nixpkgs";

    import-tree.url = "github:vic/import-tree";

    agenix.url = "github:ryantm/agenix";

    nixvim.url = "github:nix-community/nixvim/nixos-26.11";
    nixvim-unstable.url = "github:nix-community/nixvim";

    catppuccin.url = "github:catppuccin/nix/release-26.11";
    catppuccin-unstable.url = "github:catppuccin/nix";

    noctalia.url = "github:noctalia-dev/noctalia-shell";
    noctalia.inputs.nixpkgs.follows = "nixpkgs-unstable";

    zen-browser.url = "github:youwen5/zen-browser-flake";

    jovian.url = "github:Jovian-Experiments/Jovian-NixOS";
    jovian.inputs.nixpkgs.follows = "nixpkgs-unstable";

    # funny stuff
    cubiprobs.url = "github:pmeinhold/cubiprobs";
  };

  outputs = inputs:
    inputs.flake-parts.lib.mkFlake { inherit inputs; } {
      systems = [ "x86_64-linux" "aarch64-darwin" ];

      imports = [
        # "Enables" flake parts modules
        inputs.flake-parts.flakeModules.modules
        # Imports all of the top-level modules (the files under `./modules`)
        (inputs.import-tree ./modules)
      ];
    };
}
