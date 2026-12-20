{
  # SayoDevice O3C (8089:0009): let the logged-in user open it so the browser
  # (WebHID / WebUSB) can configure it.
  flake.modules.nixos.sayodevice =
    { pkgs, ... }:
    {
      # Must be a 70-* rule: `extraRules` lands in 99-local.rules, after
      # 73-seat-late.rules has already processed the uaccess tag, so no ACL is set.
      services.udev.packages = [
        (pkgs.writeTextDir "lib/udev/rules.d/70-sayodevice.rules" ''
          SUBSYSTEM=="hidraw", ATTRS{idVendor}=="8089", ATTRS{idProduct}=="0009", TAG+="uaccess"
          SUBSYSTEM=="usb", ATTRS{idVendor}=="8089", ATTRS{idProduct}=="0009", TAG+="uaccess"
        '')
      ];
    };
}
