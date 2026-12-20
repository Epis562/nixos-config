{ config, ... }:

{
  flake.modules.homeManager.apps =
    { pkgs, ... }:
    {
      imports = [ config.flake.modules.homeManager.vesktop ];

      home.packages = with pkgs; [
        # Firefox 162 locked browser.nova.enabled; AutoConfig (mozilla.cfg,
        # written by the wrapper's extraPrefs) unlocks it and pins the old UI.
        # Stops working once Mozilla removes the old UI code (Dec 2026).
        (firefox.override {
          extraPrefs = ''
            unlockPref("browser.nova.enabled");
            lockPref("browser.nova.enabled", false);
          '';
        })
        spotify
        peazip
        kdePackages.okular
        libreoffice
        # Ships the dav1d plugin VLC 3 needs to decode AV1 (the OBS recordings).
        vlc
      ];
    };
}
