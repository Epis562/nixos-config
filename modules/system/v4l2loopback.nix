# Virtual webcams. Features add the devices they need to
# `v4l2loopback.devices` and this module loads v4l2loopback with all of them,
# since the kernel module only takes a single options line.
{
  flake.modules.nixos.v4l2loopback =
    { config, lib, ... }:
    let
      devices = lib.sortOn (d: d.number) (
        lib.mapAttrsToList (label: d: d // { inherit label; }) config.v4l2loopback.devices
      );
      join = f: lib.concatMapStringsSep "," f devices;
    in
    {
      options.v4l2loopback.devices = lib.mkOption {
        type = lib.types.attrsOf (
          lib.types.submodule {
            options.number = lib.mkOption {
              type = lib.types.ints.unsigned;
              description = "N of the /dev/videoN node.";
            };
          }
        );
        default = { };
        example = {
          "OBS Cam".number = 1;
        };
        description = "v4l2loopback devices, by card label.";
      };

      config = lib.mkIf (devices != [ ]) {
        assertions = [
          {
            assertion = lib.all (d: !lib.hasInfix "," d.label) devices;
            message = "v4l2loopback.devices: labels can't contain commas.";
          }
        ];

        boot = {
          kernelModules = [ "v4l2loopback" ];
          extraModulePackages = [ config.boot.kernelPackages.v4l2loopback ];
          extraModprobeConfig = ''
            options v4l2loopback devices=${toString (lib.length devices)} video_nr=${join (d: toString d.number)} card_label="${join (d: d.label)}" exclusive_caps=${join (_: "1")}
          '';
        };
      };
    };
}
