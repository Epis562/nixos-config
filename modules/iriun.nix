# Iriun Webcam: use a phone's camera as a wireless webcam.
# Not in nixpkgs, so it is packaged here from the official .deb.
{ ... }:

{
  flake.modules.nixos.iriun =
    { config, pkgs, lib, ... }:
    let
      iriunwebcam = pkgs.stdenv.mkDerivation rec {
        pname = "iriunwebcam";
        version = "2.9.3";

        src = pkgs.fetchurl {
          url = "http://iriun.gitlab.io/iriunwebcam-${version}.deb";
          hash = "sha256-NjU2PsZCeIrKHlo/1F7peKtvaawKDSq11orhG8SoDMk=";
        };

        nativeBuildInputs = with pkgs; [
          dpkg
          autoPatchelfHook
          qt6.wrapQtAppsHook
        ];

        buildInputs = with pkgs; [
          avahi
          alsa-lib
          libdrm
          qt6.qtbase
          stdenv.cc.cc.lib
        ];

        installPhase = ''
          runHook preInstall
          install -Dm755 usr/local/bin/iriunwebcam $out/bin/iriunwebcam
          install -Dm644 usr/share/pixmaps/iriunwebcam.png $out/share/pixmaps/iriunwebcam.png
          install -Dm644 usr/share/applications/iriunwebcam.desktop $out/share/applications/iriunwebcam.desktop
          substituteInPlace $out/share/applications/iriunwebcam.desktop \
            --replace-fail /usr/local/bin/iriunwebcam iriunwebcam
          runHook postInstall
        '';

        meta = {
          description = "Use your phone's camera as a wireless webcam";
          homepage = "https://iriun.com/";
          license = lib.licenses.unfree;
          sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
          platforms = [ "x86_64-linux" ];
          mainProgram = "iriunwebcam";
        };
      };
    in
    {
      environment.systemPackages = [ iriunwebcam ];

      # Iriun writes into a v4l2loopback device labelled "Iriun Webcam".
      # OBS's virtual camera (streaming.nix) also uses v4l2loopback with a
      # single "OBS Cam" device, so replace its options with two devices:
      # /dev/video1 for OBS and /dev/video2 for Iriun.
      boot.extraModulePackages = [ config.boot.kernelPackages.v4l2loopback ];
      boot.kernelModules = [ "v4l2loopback" ];
      boot.extraModprobeConfig = lib.mkForce ''
        options v4l2loopback devices=2 video_nr=1,2 card_label="OBS Cam,Iriun Webcam" exclusive_caps=1,1
      '';

      # The phone is found over mDNS and connects on TCP 4699.
      services.avahi = {
        enable = true;
        nssmdns4 = true;
        openFirewall = true;
      };
      networking.firewall.allowedTCPPorts = [ 4699 ];
    };
}
