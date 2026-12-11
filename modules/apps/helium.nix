{ config, lib, username, ... }:
let
  # The upstream AppImage enables Vulkan/ANGLE, which cannot create a GPU
  # surface on NVIDIA + Wayland, so the window renders nothing (invisible but
  # still clickable). Forcing software compositing makes it visible. Only
  # needed on NVIDIA hosts.
  nvidia = lib.elem "nvidia" config.services.xserver.videoDrivers;
in
{
  home-manager.users.${username} =
    { inputs, pkgs, ... }:
    let
      heliumPkg = inputs.helium.defaultPackage.${pkgs.stdenv.hostPlatform.system};

      helium =
        if nvidia then
          pkgs.symlinkJoin {
            name = "helium-wrapped";
            paths = [ heliumPkg ];
            nativeBuildInputs = [ pkgs.makeWrapper ];
            postBuild = ''
              wrapProgram $out/bin/helium --add-flags "--disable-gpu-compositing"
            '';
          }
        else
          heliumPkg;
    in
    {
      home.packages = [
        helium
      ];

      xdg.configFile."net.imput.helium/WidevineCdm/latest-component-updated-widevine-cdm".text =
        builtins.toJSON { Path = "${pkgs.widevine-cdm}/share/google/chrome/WidevineCdm"; };
    };
}
