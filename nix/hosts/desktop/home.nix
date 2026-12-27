{
  lib,
  config,
  pkgs,
  llm-agents,
  ...
}:

let
  myPkgs = import ../../pkgs { inherit pkgs; };
in
{
  imports = [
    ../../modules/home-manager/cli.nix
    ../../modules/home-manager/gui.nix
  ];

  gui.enable = true;
  services.kdeconnect.enable = true;
  nixpkgs = {
    config = {
      allowUnfree = true;
      permittedInsecurePackages = [
        "electron-39.8.10"
      ];
      allowUnfreePredicate = (_: true);
    };
  };

  home = {

    # Home Manager needs a bit of information about you and the paths it should
    # manage.
    username = "jemag";
    homeDirectory = "/home/jemag";

    # This value determines the Home Manager release that your configuration is
    # compatible with. This helps avoid breakage when a new Home Manager release
    # introduces backwards incompatible changes.
    #
    # You should not change this value, even if you update Home Manager. If you do
    # want to update the value, then make sure to first check the Home Manager
    # release notes.
    stateVersion = "24.05"; # Please read the comment before changing.

    # The home.packages option allows you to install Nix packages into your
    # environment.
    packages = with pkgs; [
      android-tools
      usbutils
      anki-bin
      herdr-desktop
      ente-auth
      myPkgs.learn-harness
      myPkgs.tuios
      # ladybird
      mangohud
      qbittorrent
      protonup-qt
      llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.nanocoder
      wineWow64Packages.full
      winetricks
      ghostty
      foot
      # # Adds the 'hello' command to your environment. It prints a friendly
      # # "Hello, world!" when run.

      # # It is sometimes useful to fine-tune packages, for example, by applying
      # # overrides. You can do that directly here, just don't forget the
      # # parentheses. Maybe you want to install Nerd Fonts with a limited number of
      # # fonts?
      # (pkgs.nerdfonts.override { fonts = [ "FantasqueSansMono" ]; })

      # # You can also create simple shell scripts directly inside your
      # # configuration. For example, this adds a command 'my-hello' to your
      # # environment:
      # (pkgs.writeShellScriptBin "my-hello" ''
      #   echo "Hello, ${config.home.username}!"
      # '')
    ];

    # Home Manager is pretty good at managing dotfiles. The primary way to manage
    # plain files is through 'home.file'.
    file = {
      ".config/wezterm" = {
        source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/wezterm/.config/wezterm";
      };
      ".config/ghostty/config" = {
        source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/ghostty/.config/ghostty/config";
      };
      ".config/foot/foot.ini" = {
        source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/foot/.config/foot/foot.ini";
      };
      ".config/waybar" = {
        source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/waybar/.config/waybar";
      };
      ".config/sway" = {
        source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/sway/.config/sway";
      };
      # Per-file so generated noctalia.toml and *-override.toml stay in the real
      # ~/.config/umbriel instead of landing in the repo.
      ".config/umbriel/config.toml" = {
        source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/umbriel/.config/umbriel/config.toml";
      };
      ".config/umbriel/gaps.toml" = {
        source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/umbriel/.config/umbriel/gaps.toml";
      };
      ".config/umbriel/toggle-override.sh" = {
        source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/umbriel/.config/umbriel/toggle-override.sh";
      };
      ".config/noctalia" = {
        source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/noctalia/.config/noctalia";
      };
      ".zshrc" = {
        source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/zsh/.zshrc";
      };
      ".zshenv" = {
        source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/zsh/.zshenv";
      };
      ".config/zsh" = {
        source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/zsh/.config/zsh";
      };
      ".ollama" = {
        source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/ollama/.ollama";
      };
      ".tmux.conf" = {
        source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/tmux/.tmux.conf";
      };
      ".ssh/config" = {
        source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/ssh/.ssh/config";
      };
      ".config/nanocoder/agents.config.json" = {
        source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/nanocoder/.config/nanocoder/agents.config.json";
      };
      ".config/herdr-app/keys.json" = {
        source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/herdr-app/.config/herdr-app/keys.json";
        force = true;
      };
      ".config/herdr-app/settings.json" = {
        source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/herdr-app/.config/herdr-app/settings.json";
        force = true;
      };
    };

    # Home Manager can also manage your environment variables through
    # 'home.sessionVariables'. These will be explicitly sourced when using a
    # shell provided by Home Manager. If you don't want to manage your shell
    # through Home Manager then you have to manually source 'hm-session-vars.sh'
    # located at either
    #
    #  ~/.nix-profile/etc/profile.d/hm-session-vars.sh
    #
    # or
    #
    #  ~/.local/state/nix/profiles/profile/etc/profile.d/hm-session-vars.sh
    #
    # or
    #
    #  /etc/profiles/per-user/jemag/etc/profile.d/hm-session-vars.sh
    #
    sessionVariables = {
      XDG_CURRENT_DESKTOP = "Umbriel"; # matches DesktopNames in umbriel.desktop
    };
  };

  programs = {
    # Let Home Manager install and manage itself.
    home-manager = {
      enable = true;
    };
    lutris = {
      enable = true;
    };

    direnv = {
      enable = true;
      nix-direnv.enable = true;
      enableZshIntegration = true;
    };

  };
}
