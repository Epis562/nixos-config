{ config, ... }:

{
  configurations.nixos.larptop.module = config.flake.modules.nixos.larptop;

  flake.modules.nixos.larptop = {
    imports = with config.flake.modules.nixos; [
      base
      desktop
      niri
      gaming
      laptop
      photocraft
      sayodevice
      docker
      flatpak
      spellcheck
      mrepis
    ];

    home-manager.sharedModules = with config.flake.modules.homeManager; [
      mauve
      larptop
    ];

    # Start dockerd on first use instead of at boot, to save battery.
    virtualisation.docker.enableOnBoot = false;

    system.stateVersion = "26.05";
  };
}
