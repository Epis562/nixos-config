# Hardware for the ThinkPad X1 Carbon Gen 9. `_hardware-configuration.nix` is
# nixos-generate-config's output, kept untouched so it can be regenerated
# (`nixos-generate-config --show-hardware-config`); additions go here.
{
  flake.modules.nixos.larptop =
    { pkgs, ... }:
    {
      imports = [ ./_hardware-configuration.nix ];

      # VA-API video decoding for Tiger Lake (iHD driver).
      hardware.graphics.extraPackages = [ pkgs.intel-media-driver ];

      # Firmware updates (BIOS, Thunderbolt, ...) with `fwupdmgr`.
      services.fwupd.enable = true;
    };
}
