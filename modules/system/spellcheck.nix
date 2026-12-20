{
  flake.modules.nixos.spellcheck =
    { pkgs, ... }:
    {
      environment.systemPackages = with pkgs; [
        hunspell
        hunspellDicts.fr-moderne
        hunspellDicts.en_US
        aspell
        aspellDicts.fr
        aspellDicts.en
      ];

      # One directory with every installed hunspell dictionary.
      environment.pathsToLink = [ "/share/hunspell" ];
      environment.variables.DICPATH = "/run/current-system/sw/share/hunspell";
    };
}
