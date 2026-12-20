{
  flake.modules.homeManager.theme =
    { pkgs, ... }:
    {
      gtk = {
        enable = true;
        theme = {
          name = "Adwaita-dark";
          package = pkgs.gnome-themes-extra;
        };
        gtk3.extraConfig = {
          gtk-application-prefer-dark-theme = true;
        };
        # No gtk4 equivalent: GTK 4 and libadwaita follow the dconf
        # `color-scheme` below (libadwaita warns if this setting is used).
      };

      home.pointerCursor = {
        enable = true;
        name = "Adwaita";
        package = pkgs.adwaita-icon-theme;
        size = 24;
        gtk.enable = true;
        x11.enable = true;
      };

      dconf.settings = {
        "org/gnome/desktop/interface" = {
          color-scheme = "prefer-dark";
          gtk-theme = "Adwaita-dark";
        };
      };

      # Breeze, the native style of the KDE apps in use (Okular, Kate...).
      qt = {
        enable = true;
        platformTheme.name = "kde";
        style.name = "breeze";
      };

      # The KDE platform theme reads its colours from kdeglobals; without a
      # Plasma session to write them, Breeze Dark's scheme file is used as-is.
      xdg.configFile."kdeglobals".source =
        "${pkgs.kdePackages.breeze}/share/color-schemes/BreezeDark.colors";
    };
}
