# Iriun Webcam: use a phone's camera as a wireless webcam.
# Not in nixpkgs, so it is packaged here from the official .deb.
{
  lib,
  stdenv,
  fetchurl,
  dpkg,
  autoPatchelfHook,
  qt6,
  avahi,
  alsa-lib,
  libdrm,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "iriunwebcam";
  version = "2.9.3";

  src = fetchurl {
    url = "https://iriun.gitlab.io/iriunwebcam-${finalAttrs.version}.deb";
    hash = "sha256-NjU2PsZCeIrKHlo/1F7peKtvaawKDSq11orhG8SoDMk=";
  };

  nativeBuildInputs = [
    dpkg
    autoPatchelfHook
    qt6.wrapQtAppsHook
  ];

  buildInputs = [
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
})
