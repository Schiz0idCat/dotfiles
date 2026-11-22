{
  config,
  lib,
  ...
}:
{
  home.file =
    {
      ".local/bin/panels.sh" = {
        source = config.my.dotfile ".local/bin/panels.sh";
      };
      ".local/bin/power.sh" = {
        source = config.my.dotfile ".local/bin/power.sh";
      };
      ".local/bin/player.sh" = {
        source = config.my.dotfile ".local/bin/player.sh";
      };
      ".local/bin/bluetooth.sh" = {
        source = config.my.dotfile ".local/bin/bluetooth.sh";
      };
      ".local/bin/network.sh" = {
        source = config.my.dotfile ".local/bin/network.sh";
      };
      ".local/bin/hdmi-audio" = {
        source = config.my.dotfile ".local/bin/hdmi-audio";
      };
    }
    // lib.optionalAttrs (builtins.elem "dev" config.my.enabledPacks) {
      ".local/bin/work_flow" = {
        source = config.my.dotfile ".local/bin/work_flow";
      };
    };
}
