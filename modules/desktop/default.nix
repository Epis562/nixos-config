{ config, ... }:

# The graphical session, minus the compositor: hosts import `niri` or
# `hyprland` next to this. Pulls in the system side of every desktop feature
# and hands their home-manager side to every home-manager user on the host.
{
  flake.modules.nixos.desktop =
    { pkgs, ... }:
    {
      imports = with config.flake.modules.nixos; [
        greetd
        audio
        noctalia
      ];

      home-manager.sharedModules = [ config.flake.modules.homeManager.desktop ];

      hardware.bluetooth.enable = true;
      services.gvfs.enable = true;

      fonts.packages = with pkgs; [
        nerd-fonts.jetbrains-mono
        noto-fonts
        noto-fonts-cjk-sans
        noto-fonts-color-emoji
      ];

      environment.systemPackages = with pkgs; [
        brightnessctl
        wlr-randr
      ];

      # GTK as the fallback portal; each compositor module adds its own
      # (gnome for niri, hyprland for Hyprland) and the routing for it.
      xdg.portal = {
        enable = true;
        extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
        config.common.default = [ "gtk" ];
      };
    };

  flake.modules.homeManager.desktop =
    { pkgs, ... }:
    {
      imports = with config.flake.modules.homeManager; [
        noctalia
        fuzzel
        alacritty
        theme
        audio
      ];

      home.packages = with pkgs; [
        wl-clipboard
        libnotify
        wdisplays
        nautilus
        sushi
        ffmpegthumbnailer
      ];

      xdg.mimeApps = {
        enable = true;
        defaultApplications = {
          "inode/directory" = [ "org.gnome.Nautilus.desktop" ];
        };
      };
    };
}
