# X11 apps on this laptop go through xwayland-satellite instead of Hyprland's
# built-in Xwayland.
#
# Hyprland starts its own Xwayland with `-listenfd`. Unlike the older
# `-listen`, that flag does not set TRANS_NOXAUTH, so the X server demands
# authorization from every client, but Hyprland never writes an Xauthority
# file and never passes `-auth`, and XAUTHORITY is unset in both the session
# and Xwayland's own environment. So XOpenDisplay fails for every X11 client;
# aseprite then derefs the NULL Display* and segfaults.
#
# xwayland-satellite runs its own Xwayland and handles auth itself; its windows
# arrive as ordinary Wayland clients. The service below runs it on :0. The
# mutable ~/.config/hypr/hyprland.lua turns Hyprland's built-in Xwayland off
# (so :0 is free) and sets DISPLAY=:0, in the start hook as well, because
# Hyprland unsets DISPLAY during startup when its Xwayland is off.
{ pkgs, username, ... }:
{
  environment.systemPackages = [ pkgs.xwayland-satellite ];

  home-manager.users.${username} = {
    # Also in the systemd user environment, so apps launched by user services
    # (the DMS launcher runs inside dms.service) get DISPLAY too. The session
    # start hook exports Hyprland's environment to systemd before DISPLAY is
    # set again, and that export does not unset variables it lacks.
    systemd.user.sessionVariables.DISPLAY = ":0";

    # Type=notify: the unit counts as started only once the X server accepts
    # connections, so apps launched afterwards never race it.
    systemd.user.services.xwayland-satellite = {
      Unit = {
        Description = "Xwayland outside your Wayland";
        BindsTo = [ "graphical-session.target" ];
        PartOf = [ "graphical-session.target" ];
        After = [ "graphical-session.target" ];
        Requisite = [ "graphical-session.target" ];
      };
      Service = {
        Type = "notify";
        NotifyAccess = "all";
        ExecStart = "${pkgs.xwayland-satellite}/bin/xwayland-satellite :0";
        StandardOutput = "journal";
      };
      Install.WantedBy = [ "graphical-session.target" ];
    };
  };
}
