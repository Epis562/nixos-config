{ config, inputs, ... }:

{
  flake.modules.nixos.home-manager = {
    imports = [ inputs.home-manager.nixosModules.home-manager ];

    home-manager = {
      useGlobalPkgs = true;
      useUserPackages = true;
      backupFileExtension = "backup";
      # Replace an existing .backup instead of aborting activation.
      overwriteBackup = true;
      sharedModules = [ config.flake.modules.homeManager.palette ];
    };
  };
}
