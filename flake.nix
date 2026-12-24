{
  description = "Dont really matter";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.05";
    nixpkgs-unstable.url = "github:nixos/nixpkgs/nixos-unstable";
    nixpkgs-cuda.url = "github:flox/nixpkgs/unstable";

    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
    };

    alacritty-catppuccin = {
      url = "github:catppuccin/alacritty";
      flake = false;
    };

    steam-presence = {
      url = "github:JustTemmie/steam-presence";
    };

    blender-cuda = {
      url = "github:adithyagenie/blender-cuda-nixos";
    };

    nixvim = {
      url = "github:nix-community/nixvim";
    };
  };

  outputs = {
    nixpkgs,
    nixpkgs-unstable,
    nixpkgs-cuda,
    home-manager,
    ...
  } @ inputs: let
    system = "x86_64-linux";

    pkgs = import nixpkgs {
      inherit system;
      config = {allowUnfree = true;};
    };

    pkgs-unstable = import nixpkgs-unstable {
      inherit system;
      config = {allowUnfree = true;};
    };

    pkgs-cuda = import nixpkgs-cuda {
      inherit system;
      config = {
        allowUnfree = true;
        cudaSupport = true;
      };
    };

    functions = {
      ifExists = file: pkgs.lib.optional (builtins.pathExists file) file;
    };
  in {
    nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
      inherit system;
      specialArgs = {inherit inputs functions pkgs-unstable pkgs-cuda;};
      modules = [
        ./configuration.nix
        ./device-specific/hardware-configuration.nix

        home-manager.nixosModules.home-manager
        {
          home-manager = {
            useGlobalPkgs = true;
            useUserPackages = true;
            users.elepot = import ./home.nix;
            users.guest = import ./home-guest.nix;
            extraSpecialArgs = {inherit inputs functions pkgs-unstable pkgs-cuda;};
          };
        }
      ];
    };
  };
}
