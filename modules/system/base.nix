{ config, ... }:

# Everything every host gets, regardless of what it is used for.
{
  flake.modules.nixos.base =
    { pkgs, ... }:
    {
      imports = with config.flake.modules.nixos; [
        locale
        networking
        home-manager
        vm
        auto-upgrade
        # Only declares the `v4l2loopback.devices` option; does nothing unless
        # a feature adds a device.
        v4l2loopback
      ];

      nix.settings = {
        experimental-features = [
          "nix-command"
          "flakes"
        ];
        auto-optimise-store = true;
      };
      nixpkgs.config.allowUnfree = true;
      # pkgs.<name> for the packages in packages/.
      nixpkgs.overlays = [ config.flake.overlays.default ];

      nix.gc = {
        automatic = true;
        dates = "weekly";
        options = "--delete-older-than 7d";
      };

      boot.loader.systemd-boot.enable = true;
      boot.loader.efi.canTouchEfiVariables = true;

      hardware.enableAllFirmware = true;

      environment.systemPackages = with pkgs; [
        vim
        git
        curl
        wget
        zip
        unzip
        tree
      ];
    };
}
