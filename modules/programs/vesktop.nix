{
  # Vesktop running nixpkgs' Vencord build with the GDAutoDeafen userplugin
  # baked in (https://github.com/snytex/AutoDeafen-Linux). The plugin listens on
  # 127.0.0.1:8787; the Geode mod in Geometry Dash connects there to (un)deafen.
  # Enable it once in Vencord → Plugins; the setting persists in ~/.config/vesktop.
  # Also bakes in the MuteOwnStreamAudio userplugin (on by default), which stops
  # Discord from playing your own stream's audio back to you on (un)deafen.
  flake.modules.homeManager.vesktop =
    { pkgs, ... }:
    let
      vencord = pkgs.vencord.overrideAttrs (old: {
        # If nixpkgs' Vencord ever lags behind Discord changes again (1.15.13
        # gave an empty window), pin a newer one here: override `version`,
        # `src`, `env.VENCORD_HASH` and `pnpmDeps.outputHash`, and drop any
        # nixpkgs `patches`/`postPatch` already upstream in that version.

        # preBuild rather than postPatch: postPatch feeds into pnpmDeps' hash.
        preBuild = (old.preBuild or "") + ''
          mkdir -p src/userplugins/gdAutoDeafen
          cp ${./_gdAutoDeafen}/*.ts src/userplugins/gdAutoDeafen/
          # Fixes doubled stream audio on (un)deafen; see the file's header.
          mkdir -p src/userplugins/muteOwnStreamAudio
          cp ${./_muteOwnStreamAudio}/*.ts src/userplugins/muteOwnStreamAudio/
        '';
      });
    in
    {
      home.packages = [
        (pkgs.vesktop.override {
          withSystemVencord = true;
          inherit vencord;
        })
      ];
    };
}
