{
  flake.modules.homeManager.apps =
    { pkgs, ... }:
    {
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
        # VLC 3 only decodes AV1 (the OBS recordings) through its own dav1d
        # plugin, which nixpkgs doesn't build.
        (vlc.overrideAttrs (old: {
          buildInputs = old.buildInputs ++ [ dav1d ];
        }))
      ];
    };
}
