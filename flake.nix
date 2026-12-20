{
  description = "NixOS + Niri/Hyprland + Noctalia Shell Multi-Host (dendritic)";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };

    import-tree.url = "github:vic/import-tree";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Deliberately not following our nixpkgs: the `cachix` branch is built
    # against its own lock, so this keeps hits on noctalia.cachix.org.
    noctalia.url = "github:noctalia-dev/noctalia/cachix";

    # Declarative Flatpak remotes/packages (services.flatpak.packages).
    nix-flatpak.url = "github:gmodena/nix-flatpak/?ref=latest";

    # Prebuilt nix-index database, for command-not-found and comma.
    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    claude-desktop = {
      # repackages Anthropic's official Linux .deb
      url = "github:aaddrick/claude-desktop-debian";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.flake-parts.follows = "flake-parts";
    };
  };

  # Every .nix file under ./modules is a flake-parts module (paths containing
  # a `/_` segment are ignored by import-tree).
  outputs = inputs: inputs.flake-parts.lib.mkFlake { inherit inputs; } (inputs.import-tree ./modules);
}
