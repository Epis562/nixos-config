# Settings for `nix run .#vm-<host>` (see flake/hosts.nix). They only apply
# to the VM build, never to the real system.
{
  flake.modules.nixos.vm =
    { lib, ... }:
    {
      virtualisation.vmVariant = {
        # Throwaway VMs shouldn't pull upgrades from GitHub or GC (forced over
        # the host's own settings, which the VM inherits).
        system.autoUpgrade.enable = lib.mkForce false;
        nix.gc.automatic = lib.mkForce false;

        virtualisation = {
          memorySize = 6144;
          cores = 4;
          diskSize = 20480;
          # Accelerated virtio GPU, needed by Wayland compositors.
          qemu.options = [
            "-vga none"
            "-device virtio-vga-gl"
            "-display gtk,gl=on"
          ];
        };
      };
    };
}
