{
  lib,
  config,
  pkgs,
  llm-agents,
  pkgs-c06b4ae3,
  pkgs-stable,
  ...
}:

let
  myPkgs = import ../../pkgs { inherit pkgs; };

  azureCli = pkgs-c06b4ae3.azure-cli.withExtensions [
    pkgs-c06b4ae3.azure-cli.extensions.azure-devops
    pkgs-c06b4ae3.azure-cli.extensions.fzf
    pkgs-c06b4ae3.azure-cli.extensions.resource-graph
  ];

  # The few Windows programs used from WSL, linked into one directory so the
  # Windows PATH can stay off (appendWindowsPath = false / interop.includePath =
  # false). Listing the /mnt/c PATH dirs takes ~11 s over 9P, which stalled the
  # tuios launcher and zsh command lookup. Add a line here for anything missing.
  winUser = "/mnt/c/Users/brassarddesjardinsa";
  windowsBin = pkgs.linkFarm "windows-bin" (
    lib.mapAttrsToList
      (name: path: {
        name = "bin/${name}";
        inherit path;
      })
      {
        "clip.exe" = "/mnt/c/WINDOWS/system32/clip.exe";
        "cmd.exe" = "/mnt/c/WINDOWS/system32/cmd.exe";
        "wsl.exe" = "/mnt/c/WINDOWS/system32/wsl.exe";
        "explorer.exe" = "/mnt/c/WINDOWS/explorer.exe";
        "powershell.exe" = "/mnt/c/WINDOWS/System32/WindowsPowerShell/v1.0/powershell.exe";
        "rundll32.exe" = "/mnt/c/WINDOWS/system32/rundll32.exe";
        "wt.exe" = "${winUser}/AppData/Local/Microsoft/WindowsApps/wt.exe";
        "winget.exe" = "${winUser}/AppData/Local/Microsoft/WindowsApps/winget.exe";
        "codium" = "${winUser}/scoop/apps/vscodium/current/bin/codium";
      }
  );
in
{
  imports = [
    ../../modules/home-manager/cli.nix
    ../../modules/home-manager/gui.nix
  ];

  nixpkgs = {
    config = {
      allowUnfree = true;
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
      windowsBin
      argocd
      argonaut
      azureCli
      (aks-mcp-server.override { azure-cli = azureCli; })
      myPkgs.mcp-whisker-go
      cyclonedx-cli
      llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.claude-code
      llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.copilot-cli
      prometheus-alertmanager
      prometheus
      postgresql
      syft
      myPkgs.sbomqs
      myPkgs.sbom-tools
      myPkgs.sbomasm
      oras
      azure-storage-azcopy
      # azure-storage-azcopy
      buildkit
      calicoctl
      cilium-cli
      pkgs-stable.checkov
      memcached
      cmctl
      cosign
      cri-tools
      dockle
      falcoctl
      grafana-loki
      grafana-alloy
      hubble
      jfrog-cli
      egctl
      maven
      pack
      powershell
      radare2
      regsync
      regbot
      regctl
      skopeo
      sonar-scanner-cli
      step-cli
      swaks # Swiss Army Knife for SMTP testing
      terraform
      terragrunt
      tflint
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
      ".zshrc" = {
        source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/zsh-wsl/.zshrc";
      };
      ".zshenv" = {
        source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/zsh-wsl/.zshenv";
      };
      ".config/zsh" = {
        source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/zsh-wsl/.config/zsh";
      };
      ".config/powershell" = {
        source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/powershell/.config/powershell";
      };
      ".tmux.conf" = {
        source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dotfiles/tmux-wsl/.tmux.conf";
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
      # EDITOR = "vi";
    };

    activation.opencode-model-router = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      PLUGIN_DIR="${config.home.homeDirectory}/.local/share/opencode-plugins/opencode-model-router"
      if [ -d "$PLUGIN_DIR" ]; then
        chmod -R u+w "$PLUGIN_DIR"
        rm -rf "$PLUGIN_DIR"
      fi
      mkdir -p "$PLUGIN_DIR"
      cp -r "${myPkgs.opencode-model-router}/src" "$PLUGIN_DIR/src"
      chmod -R u+w "$PLUGIN_DIR/src"
      cp "${myPkgs.opencode-model-router}/package.json" "$PLUGIN_DIR/package.json"
      ln -sf "${config.home.homeDirectory}/dotfiles/opencode/opencode-model-router-tiers.json" "$PLUGIN_DIR/tiers.json"
    '';

    # noctty (Windows Ghostty fork) reads its config from NTFS and cannot
    # follow a symlink into the WSL filesystem, so copy it instead of
    # mkOutOfStoreSymlink. Edits made in noctty's Settings UI are overwritten
    # on the next switch - change ghostty-wsl/ instead.
    activation.noctty-config = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      NOCTTY_DIR="${winUser}/AppData/Local/noctty"
      if [ -d "${winUser}" ]; then
        run install -D -m 644 \
          "${config.home.homeDirectory}/dotfiles/ghostty-wsl/AppData/Local/noctty/config.ghostty" \
          "$NOCTTY_DIR/config.ghostty"
      fi
    '';
  };

  # Arch started this from its own ssh-agent.socket systemd preset; NixOS has no
  # such preset. Socket is $XDG_RUNTIME_DIR/ssh-agent (no .socket suffix) and
  # zsh-wsl/.zshenv exports it - HM's shell integration cannot, since zsh here is
  # an out-of-store symlink rather than HM-managed.
  services.ssh-agent.enable = true;

  programs = {
    # Let Home Manager install and manage itself.
    home-manager = {
      enable = true;
    };

    direnv = {
      enable = true;
      nix-direnv.enable = true;
      enableZshIntegration = true;
    };

  };
}
