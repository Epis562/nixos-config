{
  # Iriun Webcam: use a phone's camera as a wireless webcam. Packaged in
  # packages/_iriunwebcam.nix.
  flake.modules.nixos.iriun =
    { pkgs, ... }:
    {
      environment.systemPackages = [ pkgs.iriunwebcam ];

      # Iriun writes into a v4l2loopback device labelled "Iriun Webcam"
      # (/dev/video2; OBS's virtual camera is /dev/video1).
      v4l2loopback.devices."Iriun Webcam".number = 2;

      # The phone is found over mDNS and connects on TCP 4699.
      services.avahi = {
        enable = true;
        nssmdns4 = true;
        openFirewall = true;
      };
      networking.firewall.allowedTCPPorts = [ 4699 ];
    };
}
