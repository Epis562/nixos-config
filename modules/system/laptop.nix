{
  flake.modules.nixos.laptop = {
    services = {
      tlp.enable = true;
      thermald.enable = true;
      upower.enable = true;
    };
  };
}
