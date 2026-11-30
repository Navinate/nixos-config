{
  # Only the keyboard (and power button) should wake from sleep; stop the
  # Logitech mouse receiver from waking it on any bump.
  services.udev.extraRules = ''
    ACTION=="add", SUBSYSTEM=="usb", ATTR{idVendor}=="046d", ATTR{idProduct}=="c539", ATTR{power/wakeup}="disabled"
  '';
}
