{
  # PhotoCraft image editor; packaged in packages/_photocraft.nix.
  flake.modules.nixos.photocraft =
    { pkgs, ... }:
    {
      environment.systemPackages = [ pkgs.photocraft ];
    };
}
