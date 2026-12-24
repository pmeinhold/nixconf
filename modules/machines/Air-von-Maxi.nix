{ inputs, ... }:
{
  # First switch:
  #   sudo nix run nix-darwin/nix-darwin-26.11#darwin-rebuild -- switch --flake .#Air-von-Maxi
  # Afterwards:
  #   sudo darwin-rebuild switch --flake .#Air-von-Maxi
  #
  # Deliberately minimal, since the Mac is shared with another (non-nix) admin
  # user: no users.knownUsers, no homebrew module.
  flake.darwinConfigurations.Air-von-Maxi = inputs.nix-darwin.lib.darwinSystem {
    modules = [
      inputs.agenix.darwinModules.default

      ({ config, lib, pkgs, ... }: {
        nixpkgs.hostPlatform = "aarch64-darwin";
        nixpkgs.config.allowUnfree = true;

        # Set to false if switching to Determinate Nix (it manages the daemon itself)
        nix.enable = true;
        nix.settings.experimental-features = lib.mkIf config.nix.enable [ "nix-command" "flakes" ];
        nix.gc = lib.mkIf config.nix.enable {
          automatic = true;
          interval = { Weekday = 0; Hour = 3; Minute = 0; };
          options = "--delete-older-than 30d";
        };

        # Puts nix paths into fish's environment. Set as login shell manually:
        #   chsh -s /run/current-system/sw/bin/fish
        programs.fish.enable = true;
        environment.shells = [ pkgs.fish ];

        # Informational only (not in users.knownUsers, so the account is not managed)
        users.users.paulm.home = "/Users/paulm";
        # Receives user-level system.defaults (Dock, Finder, ...)
        system.primaryUser = "paulm";

        environment = {
          systemPackages = with pkgs; [
            git
            gnupg
            jujutsu
            inputs.agenix.packages.${stdenv.hostPlatform.system}.default
          ];
          variables.EDITOR = "nvim";
        };

        system.stateVersion = 7;
      })
    ];
  };
}
