{ pkgs, ... }:
{
  # Pointer cursor. GTK theme, icons and light/dark are owned by DMS.
  home.pointerCursor = {
    name = "Bibata-Modern-Classic";
    package = pkgs.bibata-cursors;
    size = 24;
    gtk.enable = true;
  };
}
