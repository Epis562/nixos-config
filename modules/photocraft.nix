# PhotoCraft: ArtCraft's open-source image editor (PSD/PSB, layers, masks).
# Not in nixpkgs; packaged here from the official release AppImage.
# (Upstream's own flake fails to build at v0.24.6: a stale egui_demo_lib
# cargo patch, so the AppImage is used instead.)
{ ... }:

{
  flake.modules.nixos.photocraft =
    { pkgs, lib, ... }:
    let
      pname = "photocraft";
      version = "0.24.6";

      src = pkgs.fetchurl {
        url = "https://github.com/storytold/photocraft/releases/download/v${version}/photocraft-${version}-linux-x86_64.AppImage";
        hash = "sha256-mXFV5sDu7IS5ABH10uQJQU1zC55i3BeyA/+xjty4mfo=";
      };

      contents = pkgs.appimageTools.extract { inherit pname version src; };

      photocraft = pkgs.appimageTools.wrapType2 {
        inherit pname version src;

        extraInstallCommands = ''
          desktop=$(find ${contents} -maxdepth 1 -name '*.desktop' | head -n1)
          install -Dm644 "$desktop" $out/share/applications/${pname}.desktop
          sed -i 's|^Exec=[^ ]*|Exec=${pname}|' $out/share/applications/${pname}.desktop
          if [ -d ${contents}/usr/share/icons ]; then
            mkdir -p $out/share
            cp -r ${contents}/usr/share/icons $out/share/
          fi
        '';

        meta = {
          description = "Open-source photo editor written in Rust, part of the ArtCraft Crafting Apps";
          homepage = "https://github.com/storytold/photocraft";
          license = with lib.licenses; [ mit asl20 ];
          sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
          platforms = [ "x86_64-linux" ];
          mainProgram = pname;
        };
      };
    in
    {
      environment.systemPackages = [ photocraft ];
    };
}
