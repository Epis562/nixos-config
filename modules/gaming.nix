{
  flake.modules.nixos.gaming =
    { pkgs, ... }:
    {
      programs.steam = {
        enable = true;
        remotePlay.openFirewall = true;
        dedicatedServer.openFirewall = true;
        extraCompatPackages = [ pkgs.proton-ge-bin ];
      };
      
      # `gamemoderun %command%` / `gamescope -- %command%` in Steam launch options.
      programs.gamemode.enable = true;
      programs.gamescope = {
        enable = true;
        capSysNice = true;
      };

      # SayoDevice O3C (8089:0009): let the logged-in user open it so the browser
      # (WebHID / WebUSB) can configure it.
      # Must be a 70-* rule: `extraRules` lands in 99-local.rules, after
      # 73-seat-late.rules has already processed the uaccess tag, so no ACL is set.
      services.udev.packages = [
        (pkgs.writeTextDir "lib/udev/rules.d/70-sayodevice.rules" ''
          SUBSYSTEM=="hidraw", ATTRS{idVendor}=="8089", ATTRS{idProduct}=="0009", TAG+="uaccess"
          SUBSYSTEM=="usb", ATTRS{idVendor}=="8089", ATTRS{idProduct}=="0009", TAG+="uaccess"
        '')
      ];

      environment.systemPackages = with pkgs; [
        mangohud
        protonplus
	prismlauncher
      ];
    };
}
