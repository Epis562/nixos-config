# Streaming and recording.
{ config, ... }:

{
  flake.modules.nixos.streaming =
    { pkgs, ... }:
    {
      # OBS's virtual camera. Set up through system/v4l2loopback.nix rather
      # than `programs.obs-studio.enableVirtualCamera`, whose fixed options
      # line can't coexist with other loopback devices (iriun.nix).
      v4l2loopback.devices."OBS Cam".number = 1;

      programs.obs-studio = {
        enable = true;
        plugins = with pkgs.obs-studio-plugins; [
          wlrobs
          obs-pipewire-audio-capture
          obs-vkcapture
          obs-vaapi
          obs-backgroundremoval
        ];
      };

      # Low-overhead hardware-encoded recording and instant replays.
      programs.gpu-screen-recorder.enable = true;
      environment.systemPackages = [ pkgs.gpu-screen-recorder-gtk ];
    };
}
