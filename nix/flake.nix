{
  description = "Home manager configuration";
  nixConfig = {
    extra-substituters = [
      "https://cache.nixos.org"
      "https://nix-community.cachix.org"
    ];
    extra-trusted-public-keys = [
      "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
    ];
  };

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    nixpkgs-stable = {
      url = "github:nixos/nixpkgs/release-25.11";
    };

    nixpkgs-c06b4ae3 = {
      url = "github:nixos/nixpkgs/c06b4ae3d6599a672a6210b7021d699c351eebda";
    };

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixos-wsl = {
      url = "github:nix-community/NixOS-WSL/main";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    llama-cpp = {
      # use `github:ggml-org/llama.cpp` to track master,
      # or pin the release as below
      url = "github:ggml-org/llama.cpp/v1.1.1";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    zig-overlay = {
      url = "github:mitchellh/zig-overlay";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    zls = {
      url = "github:zigtools/zls/0.17.0";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    llm-agents = {
      url = "github:numtide/llm-agents.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      nixpkgs,
      nixpkgs-c06b4ae3,
      nixpkgs-stable,
      home-manager,
      ...
    }@inputs:
    let
      lib = nixpkgs.lib;
      system = "x86_64-linux";
      pkgs = import nixpkgs {
        inherit system;
        overlays = import ./overlays.nix ++ [ inputs.zig-overlay.overlays.default ];
      };
      pkgs-c06b4ae3 = import nixpkgs-c06b4ae3 { inherit system; };
      pkgs-stable = import nixpkgs-stable { inherit system; };
      zlsPkg = inputs.zls.packages.${system}.zls;
    in
    {
      nixosConfigurations = {
        live = lib.nixosSystem {
          inherit system;
          modules = [
            (nixpkgs + "/nixos/modules/installer/cd-dvd/installation-cd-minimal.nix")
            ./modules/nixos/live-iso.nix
          ];
        };
        thinkpad = lib.nixosSystem {
          inherit system;
          modules = [ ./hosts/thinkpad/configuration.nix ];
        };
        desktop = lib.nixosSystem {
          inherit system;
          specialArgs = {
            llamaCppVulkan = inputs.llama-cpp.packages.${system}.vulkan;
          };
          modules = [ ./hosts/desktop/configuration.nix ];
        };
        nixvm = lib.nixosSystem {
          inherit system;
          modules = [ ./hosts/nixvm/configuration.nix ];
        };
        homelab = lib.nixosSystem {
          inherit system;
          modules = [ ./hosts/homelab/configuration.nix ];
        };
        work = lib.nixosSystem {
          inherit system;
          specialArgs = { inherit (inputs) nixos-wsl; };
          modules = [ ./hosts/work/configuration.nix ];
        };
      };
      homeConfigurations = {
        "jemag@jemag-laptop" = home-manager.lib.homeManagerConfiguration {
          inherit pkgs;
          extraSpecialArgs = {
            inherit (inputs) llm-agents;
            inherit pkgs-stable zlsPkg;
          };
          modules = [ ./hosts/laptop/home.nix ];
        };
        "jemag@WSQCIML9115246" = home-manager.lib.homeManagerConfiguration {
          inherit pkgs;
          extraSpecialArgs = {
            inherit (inputs) llm-agents;
            inherit pkgs-c06b4ae3 pkgs-stable zlsPkg;
          };
          modules = [ ./hosts/work/home.nix ];
        };
        # NixOS-WSL replacement for the Arch instance above. Both keys point at
        # the same module; drop the WSQCIML9115246 entry once Arch is retired.
        "jemag@work" = home-manager.lib.homeManagerConfiguration {
          inherit pkgs;
          extraSpecialArgs = {
            inherit (inputs) llm-agents;
            inherit pkgs-c06b4ae3 pkgs-stable zlsPkg;
          };
          modules = [ ./hosts/work/home.nix ];
        };
        "jemag@desktop" = home-manager.lib.homeManagerConfiguration {
          inherit pkgs;
          extraSpecialArgs = {
            inherit (inputs) llm-agents;
            inherit pkgs-stable zlsPkg;
          };
          modules = [ ./hosts/desktop/home.nix ];
        };
        "jemag@thinkpad" = home-manager.lib.homeManagerConfiguration {
          inherit pkgs;
          extraSpecialArgs = {
            inherit (inputs) llm-agents;
            inherit pkgs-stable zlsPkg;
          };
          modules = [ ./hosts/thinkpad/home.nix ];
        };
        "jemag@nixvm" = home-manager.lib.homeManagerConfiguration {
          inherit pkgs;
          extraSpecialArgs = {
            inherit (inputs) llm-agents;
            inherit pkgs-stable zlsPkg;
          };
          modules = [ ./hosts/nixvm/home.nix ];
        };
        "jemag@homelab" = home-manager.lib.homeManagerConfiguration {
          inherit pkgs;
          extraSpecialArgs = {
            inherit (inputs) llm-agents;
            inherit pkgs-stable zlsPkg;
          };
          modules = [ ./hosts/homelab/home.nix ];
        };
      };
    };
}
