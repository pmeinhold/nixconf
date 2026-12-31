{ config, inputs, ... }:
{
  flake.modules.homeManager.feature-shell = { lib, pkgs, ... }:
  {
    imports = [
      config.flake.modules.homeManager.feature-neovim
      config.flake.modules.homeManager.feature-tmux
      config.flake.modules.homeManager.feature-rex
      config.flake.modules.homeManager.feature-ssh
      config.flake.modules.homeManager.feature-editorconfig
      config.flake.modules.homeManager.feature-opencode
    ];

    home.packages = with pkgs; [
      sshfs
      unzip
      tree
      bitwarden-cli
      poppler-utils
    ] ++ lib.optionals stdenv.hostPlatform.isLinux [
      geteduroam-cli
    ];

    # SHELL
    programs.claude-code.enable = true;
    programs.fish = {
      enable = true;
      shellAliases = {
        "za" = "zellij a";
      };
      interactiveShellInit = #fish
      ''
        fish_vi_key_bindings
        set -U fish_greeting
      '';
    };
    programs.yazi = {
      enable = true;
      shellWrapperName = "y";
      package = inputs.nixpkgs-unstable.legacyPackages.${pkgs.stdenv.hostPlatform.system}.yazi;
      # Disable permanent deletion keys
      keymap.mgr.prepend_keymap = [
        { on = "D";         run = "noop";         desc = "Disabled permanent deletion"; }
      ];
    };
    programs.zoxide = {
      enable = true;
      enableFishIntegration = true;
      options = [
        "--cmd cd" # 'cd' is zoxide now
      ];
    };
    programs.direnv = {
      enable = true;
      nix-direnv.enable = true;
    };
    programs.git = {
      enable = true;
      ignores = [ ".direnv" ".envrc" ];
      settings = {
        user.name = "pmeinhold";
        init.defaultBranch = "main";
      };
    };
    programs.btop = {
      enable = true;
      settings.vim_keys = true;
    };
    programs.starship = { # https://starship.rs/config/
      enable = true;
      settings = {
        add_newline = false;
        format = "[ ](yellow)$username$hostname $directory $nix_shell$character";
        right_format = "$python$conda$git_branch";
        username = {
          show_always = false;
          format = "[$user](teal)";
        };
        hostname = {
          ssh_only = true;
          format = "[@](text)[$hostname](blue)";
        };
        directory = {
          format = "[$path](yellow)";
          truncate_to_repo = true;
          truncation_symbol = "";
          read_only = "󰍁";
        };
        python.format = "[ $virtualenv ](blue)";
        conda.format = "[🅒 $environment ](blue)";
        nix_shell.format = "[󱄅 ](blue)";
        git_branch.format = "[ $branch(:$remote_branch)](teal)";
      };
    };
  };
}
