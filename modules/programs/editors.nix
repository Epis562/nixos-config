{ config, ... }:

{
  flake.modules.homeManager.editors =
    { pkgs, ... }:
    {
      imports = [ config.flake.modules.homeManager.neovim ];

      home.packages = with pkgs; [
        vscode
        intellij-idea
        webstorm
        kdePackages.kate
      ];
    };
}
