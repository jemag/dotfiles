{
  config,
  lib,
  pkgs,
  llamaCppVulkan,
  ...
}:

{
  imports = [
    ./hardware-configuration.nix
    ../../modules/nixos/base.nix
  ];

  networking.hostName = "desktop"; # Define your hostname.
  systemd.network.enable = false;

  boot.kernelParams = [
    "amd_pstate=disable" # not supported by 3700x
    "preempt=full" # kernel becomes preemptible at almost every point in its execution, better for audio/gaming
    "zswap.enabled=1" # enables zswap
    "zswap.compressor=zstd" # compression algorithm
    "zswap.max_pool_percent=20" # maximum percentage of RAM that zswap is allowed to use
    "zswap.shrinker_enabled=1" # whether to shrink the pool proactively on high memory pressure
    "amdgpu.hdmi_hpd_debounce_delay_ms=1500"
  ];

  services.pipewire.extraConfig.pipewire."98-crackling-fix" = {
    "context.properties" = {
      "default.clock.quantum" = 512;
      "default.clock.min-quantum" = 512;
      "default.clock.max-quantum" = 8192;
    };
  };

  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
  };

  services.blueman.enable = true;
  powerManagement.cpuFreqGovernor = "performance";
  users.users.jemag.extraGroups = [
    "wheel"
    "docker"
    "render"
    "video"
    "libvirtd"
  ];

  programs.virt-manager.enable = true;
  virtualisation.libvirtd.enable = true;
  systemd.services.libvirt-network-default = {
    wantedBy = [ "multi-user.target" ];
    after = [ "libvirtd.service" ];
    requires = [ "libvirtd.service" ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      ExecStart = "${pkgs.bash}/bin/bash -c '${pkgs.libvirt}/bin/virsh net-start default || true'";
    };
  };

  programs.steam.enable = true;
  programs.umbriel.enable = true;
  programs.noctalia.enable = true; # started from Umbriel's [general] autostart, not systemd
  services.upower.enable = true; # Noctalia power/battery widgets

  # Fallback session for stage 1 only, deleted in stage 2. It is deliberately bare:
  # no mako, because its D-Bus activation file would compete with Noctalia for
  # org.freedesktop.Notifications.
  programs.sway = {
    enable = true;
    wrapperFeatures.gtk = true;
    extraPackages = with pkgs; [
      swaylock
      swayidle
      foot
    ];
  };
  programs.kdeconnect.enable = true;

  virtualisation.docker.enable = true;

  # Strata's engine (~/.local/share/strata/components) is a prebuilt generic-Linux binary that
  # bundles its own ROCm/HIP. nix-ld gives it a dynamic loader and the system libraries it
  # expects. The HIP runtime reaches the GPU via /dev/kfd + /dev/dri (user is already in render/video).
  programs.nix-ld = {
    enable = true;
    libraries = with pkgs; [
      stdenv.cc.cc.lib # libstdc++, libgcc_s
      zlib
      zstd
      libdrm # libdrm_amdgpu, used by the HIP runtime
      numactl # libnuma, used by ROCr
      elfutils # libelf
      libffi
      xz
      bzip2
    ];
  };

  services.gnome.gnome-keyring.enable = true;

  environment.systemPackages = with pkgs; [
    dnsmasq
    killall
    wl-clipboard
    wf-recorder
    grim
    slurp
    libnotify # notify-send; Noctalia is the notification server
    gnumake
    gcc
    gnome-keyring
    autoconf
    automake
    libtool
    lm_sensors
    # WARNING: mullvad can break networking even when reverting to preivious generation
    # mullvad-vpn
    # mullvad-browser
    kdePackages.dolphin
    wezterm
    vlc
    wget
    python314Packages.huggingface-hub
    rocmPackages.clr
    rocmPackages.rocblas
    rocmPackages.rocm-smi
    rocmPackages.rocminfo
    llamaCppVulkan
    strata-cli # client only; `strata launch` downloads the HIP engine (needs nix-ld below)
  ];

  # Fix for Dolphin lacking file associations
  environment.etc."xdg/menus/applications.menu".source =
    "${pkgs.kdePackages.plasma-workspace}/etc/xdg/menus/plasma-applications.menu";

  services.displayManager.noctalia-greeter = {
    enable = true; # also enables greetd, accounts-daemon, polkit
    cursorTheme = {
      package = pkgs.bibata-cursors;
      name = "Bibata-Original-Classic"; # same theme as gui.nix
    };
    settings = {
      cursor.size = 22;
      keyboard.layout = "us";
    };
    # lets `noctalia msg greeter-sync` push wallpaper/colours/monitor layout without a password
    passwordlessSyncUsers = [ "jemag" ];
  };
  services.displayManager.defaultSession = "umbriel";
  # services.mullvad-vpn.enable = true;
  # services.mullvad-vpn.package = pkgs.mullvad-vpn;

  services.syncthing = {
    enable = true;
    user = "jemag";
    dataDir = "/home/jemag";
    configDir = "/home/jemag/.config/syncthing";
    openDefaultPorts = true;
    settings = {
      devices = {
        "pixel7" = {
          id = "RPTKM3C-B57PYYP-4PLM32G-XQPHDH4-JPMVDQ5-GPJWZLA-3QKKWVT-B2J7QAE";
        };
      };
      folders = {
        "obsidian" = {
          id = "obsidian";
          path = "/home/jemag/H/obsidian";
          devices = [ "pixel7" ];
        };
        # "camera" = {
        #   id = "pixel_7_n5v1-photos";
        #   type = "receiveonly";
        #   path = "/home/jemag/syncthing/camera";
        #   devices = [ "pixel7" ];
        # };
        # "pictures" = {
        #   id = "o2cnd-52gae";
        #   type = "receiveonly";
        #   path = "/home/jemag/syncthing/pictures";
        #   devices = [ "pixel7" ];
        # };
      };
      gui = {
        user = "jemag";
      };
    };
  };

  # NOTE: password for the user must be configured using smbpasswd -a jemag
  services.samba = {
    enable = true;
    openFirewall = true;
    settings = {
      global = {
        workgroup = "WORKGROUP";
        "invalid users" = [ "root" ];
        "passwd program" = "/run/wrappers/bin/passwd %u";
        security = "user";
        "guest ok" = "no";
      };
      jemag = {
        browseable = "yes";
        comment = "Home directories";
        path = "/home/jemag";
        "read only" = "yes";
        "valid users" = "jemag";
      };
    };
  };
  services.samba-wsdd = {
    enable = true;
    openFirewall = true;
  };

  services.xserver.videoDrivers = [ "amdgpu" ];

  xdg.portal = {
    enable = true;
    # The umbriel module adds xdg-desktop-portal-umbriel and its umbriel-portals.conf
    # through configPackages. Setting xdg.portal.config.umbriel here would replace
    # that file, so it is left alone. gtk stays installed for the file chooser.
    extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
  };

  networking.firewall.enable = true;
}
