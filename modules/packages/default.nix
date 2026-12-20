# Packages that aren't in nixpkgs. Each `_<name>.nix` is a regular
# callPackage-style package; this file exposes them as `pkgs.<name>` on every
# host (through the overlay, added in system/base.nix) and as
# `nix build .#<name>`.
{
  config,
  inputs,
  lib,
  ...
}:

let
  packages = {
    iriunwebcam = ./_iriunwebcam.nix;
    photocraft = ./_photocraft.nix;
  };
in
{
  flake.overlays.default = final: _prev: lib.mapAttrs (_: file: final.callPackage file { }) packages;

  perSystem =
    { system, pkgs, ... }:
    {
      # Same nixpkgs as the hosts, with unfree allowed (Iriun is unfree).
      _module.args.pkgs = import inputs.nixpkgs {
        inherit system;
        config.allowUnfree = true;
        overlays = [ config.flake.overlays.default ];
      };

      packages = lib.mapAttrs (name: _: pkgs.${name}) packages;
    };
}
