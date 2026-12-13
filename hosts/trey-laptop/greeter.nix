# Login screen monitors. External displays come up at their preferred mode;
# the laptop panel (eDP-1) is on only while the lid is open, so a docked laptop
# with the lid shut shows the greeter on the external screen only.
{ ... }:
{
  programs.dms-greeter.compositor.customConfig = ''
    hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })

    local function apply_lid()
        local f = io.open("/proc/acpi/button/lid/LID0/state", "r")
        local state = f and f:read("*a") or ""
        if f then f:close() end
        if state:find("closed") then
            hl.monitor({ output = "eDP-1", disabled = true })
        else
            hl.monitor({ output = "eDP-1", mode = "preferred", position = "auto", scale = 1 })
        end
    end
    apply_lid()
    hl.bind("switch:Lid Switch", apply_lid, { locked = true })

    hl.config({ misc = { disable_hyprland_logo = true, disable_splash_rendering = true } })
  '';
}
