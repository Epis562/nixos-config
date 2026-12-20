{ config, inputs, ... }:

{
  flake.modules.homeManager.dev =
    { pkgs, ... }:
    {
      imports = [ config.flake.modules.homeManager.git ];

      # uv only uses the Nix python3 below: the Pythons it would download
      # are generic Linux binaries that don't run on NixOS.
      programs.uv = {
        enable = true;
        settings = {
          python-downloads = "never";
          python-preference = "only-system";
        };
      };

      home.packages = with pkgs; [
        python3
        jetbrains.jdk
        maven
        gcc
        elmPackages.nodejs
        antigravity-cli
        claude-code
	opencode
        inputs.claude-desktop.packages.${pkgs.stdenv.hostPlatform.system}.claude-desktop-fhs
      ];
    };
}
