# `nix fmt` formats every .nix file with nixfmt. The generated hardware
# configs are left as nixos-generate-config wrote them, so they can be
# overwritten with fresh output.
{
  perSystem =
    { pkgs, ... }:
    {
      formatter = pkgs.nixfmt-tree.override {
        settings.global.excludes = [ "modules/hosts/*/_hardware-configuration.nix" ];
      };
    };
}
