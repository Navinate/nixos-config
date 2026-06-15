{ username, ... }:
{
  home-manager.users.${username} =
    {
      programs.firefox = {
        enable = true;
        # Pin to legacy path; 26.05 default is $XDG_CONFIG_HOME/mozilla/firefox.
        # Switching means moving ~/.mozilla/firefox by hand.
        configPath = ".mozilla/firefox";
        # Profiles, extensions, prefs can be declared here later.
        # See: https://nix-community.github.io/home-manager/options.xhtml#opt-programs.firefox
        profiles = {
          kida = {
            id = 0;
            isDefault = true;
          };
        };
      };
    };
}
