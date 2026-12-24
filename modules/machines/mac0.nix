{ inputs, ... }:
{
  # Deliberately minimal, since the Mac is shared with another (non-nix) admin
  # user: no users.knownUsers, no homebrew module.
  #
  # Setup:
  # 1. Install Nix:  sh <(curl -L https://nixos.org/nix/install)
  # 2. First switch: sudo nix run nix-darwin/nix-darwin-26.11#darwin-rebuild -- switch --flake .#mac0
  #    Afterwards:   sudo darwin-rebuild switch --flake .#mac0
  # 3. Karabiner driver: install the Karabiner-DriverKit-VirtualHIDDevice.pkg
  #    (github.com/pqrs-org) whose version matches
  #      nix eval --raw .#darwinConfigurations.mac0.pkgs.kanata.passthru.darwinDriverVersion
  #    then activate it (allow the extension in Privacy & Security):
  #      sudo '/Applications/.Karabiner-VirtualHIDDevice-Manager.app/Contents/MacOS/Karabiner-VirtualHIDDevice-Manager' activate
  #    The daemon is started by launchd below. Wrong version? Run the scripts in
  #    /Library/Application Support/org.pqrs/Karabiner-DriverKit-VirtualHIDDevice/scripts/uninstall/, reboot.
  # 4. Layout: add EurKEY (Next) to ~/Library/Keyboard Layouts/ and select it in Input Sources.
  # 5. Miryoku: config is modules/features/kanata-miryoku.kbd, installed to /etc/kanata/miryoku.kbd.
  # 6. Permissions: grant Terminal Accessibility + Input Monitoring (not kanata:
  #    its /nix/store path changes on updates). Test: sudo kanata --cfg /etc/kanata/miryoku.kbd
  # 7. Rebuild and log in: kanata starts in a hidden Terminal. Quitting Terminal stops it.
  flake.darwinConfigurations.mac0 = inputs.nix-darwin.lib.darwinSystem {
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
            kanata
            inputs.agenix.packages.${stdenv.hostPlatform.system}.default
          ];
          variables.EDITOR = "nvim";
        };

        # Karabiner VirtualHIDDevice daemon, needed by kanata for key output.
        # Requires Karabiner-DriverKit-VirtualHIDDevice (version must match
        # pkgs.kanata.passthru.darwinDriverVersion) installed and activated manually.
        launchd.daemons.karabiner-vhiddaemon.serviceConfig = {
          ProgramArguments = [
            "/Library/Application Support/org.pqrs/Karabiner-DriverKit-VirtualHIDDevice/Applications/Karabiner-VirtualHIDDevice-Daemon.app/Contents/MacOS/Karabiner-VirtualHIDDevice-Daemon"
          ];
          RunAtLoad = true;
          KeepAlive = true;
          ProcessType = "Interactive";
        };

        # Start kanata at paulm's login inside a Terminal window. Running it via
        # Terminal reuses Terminal's Accessibility/Input Monitoring grants, so nix
        # updates of kanata don't need new permissions. -g/-j open Terminal in the
        # background and hidden. Closing the window (or quitting Terminal) stops it.
        # (user agents go to ~/Library/LaunchAgents of system.primaryUser only)
        launchd.user.agents.kanata-miryoku.serviceConfig = {
          ProgramArguments = [
            "/usr/bin/open" "-g" "-j" "-a" "Terminal"
            "${pkgs.writeScript "kanata-miryoku.command" ''
              #!/bin/sh
              exec /usr/bin/sudo -n /run/current-system/sw/bin/kanata --cfg /etc/kanata/miryoku.kbd
            ''}"
          ];
          RunAtLoad = true;
        };
        security.sudo.extraConfig = ''
          paulm ALL=(root) NOPASSWD: /run/current-system/sw/bin/kanata --cfg /etc/kanata/miryoku.kbd
        '';
        environment.etc."kanata/miryoku.kbd".source = ../features/kanata-miryoku.kbd;

        system.stateVersion = 7;
      })
    ];
  };
}
