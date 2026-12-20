{
  flake.modules.homeManager.fuzzel =
    { config, lib, ... }:
    let
      p = config.palette;
    in
    {
      programs.fuzzel = {
        enable = true;
        settings = {
          # mkDefault so hosts can override them (hosts/desktop/home.nix).
          main = {
            font = lib.mkDefault "JetBrainsMono Nerd Font:size=12";
            lines = lib.mkDefault 8;
            auto-select = true;
          };
          colors = {
            background = "${p.base}e6";
            text = "${p.text}ff";
            match = "${p.primary}ff";
            selection = "${p.surface}ff";
            selection-text = "${p.textBright}ff";
            selection-match = "${p.accent}ff";
            border = "${p.accent}ff";
          };
          border = {
            radius = 8;
            width = 1;
          };
        };
      };
    };
}
