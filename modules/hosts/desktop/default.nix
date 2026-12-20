{ config, ... }:

{
  configurations.nixos.desktop.module = config.flake.modules.nixos.desktop-pc;

  flake.modules.nixos.desktop-pc =
    { pkgs, ... }:
    {
      imports = with config.flake.modules.nixos; [
        base
        desktop
        hyprland
        amd-gpu
        gaming
        streaming
        iriun
        video-editing
        photocraft
        sayodevice
        docker
        flatpak
        spellcheck
        mrepis
      ];

      home-manager.sharedModules = with config.flake.modules.homeManager; [
        lagoon
        desktop-pc
      ];

      # Newest kernel for the latest amdgpu fixes.
      boot.kernelPackages = pkgs.linuxPackages_latest;

      # S3 (deep) sleep never wakes on this AM4 board (even by RTC timer),
      # so use s2idle (modern standby) for suspend instead.
      boot.kernelParams = [ "mem_sleep_default=s2idle" ];

      # No swap partition; compressed RAM swap guards against OOM during
      # heavy builds and video editing.
      zramSwap.enable = true;

      system.stateVersion = "26.11";
    };
}
