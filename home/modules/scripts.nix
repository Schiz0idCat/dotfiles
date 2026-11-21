{
  ...
}:
{
  home.file = {
    ".local/bin/hypr-panels" = {
      source = ../../hypr/scripts/panels.sh;
      executable = true;
    };
    ".local/bin/hypr-power" = {
      source = ../../hypr/scripts/power.sh;
      executable = true;
    };
    ".local/bin/hypr-player" = {
      source = ../../hypr/scripts/player.sh;
      executable = true;
    };
    ".local/bin/hypr-bluetooth" = {
      source = ../../hypr/scripts/bluetooth.sh;
      executable = true;
    };
    ".local/bin/hypr-network" = {
      source = ../../hypr/scripts/network.sh;
      executable = true;
    };
    ".local/bin/hdmi-audio" = {
      source = ../../extras/scripts/hdmi-audio.sh;
      executable = true;
    };
    ".local/bin/work_flow" = {
      source = ../../terminal/kitty/scripts/work_flow.sh;
      executable = true;
    };
  };
}
