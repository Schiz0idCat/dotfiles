{
  pkgs,
  ...
}:
let
  scripts = pkgs.callPackage ../../pkgs/hypr-scripts.nix { };
in
{
  home.file = {
    ".local/bin/panels.sh" = {
      source = "${scripts}/bin/panels.sh";
      executable = true;
    };
    ".local/bin/power.sh" = {
      source = "${scripts}/bin/power.sh";
      executable = true;
    };
    ".local/bin/player.sh" = {
      source = "${scripts}/bin/player.sh";
      executable = true;
    };
    ".local/bin/bluetooth.sh" = {
      source = "${scripts}/bin/bluetooth.sh";
      executable = true;
    };
    ".local/bin/network.sh" = {
      source = "${scripts}/bin/network.sh";
      executable = true;
    };
    ".local/bin/hdmi-audio" = {
      source = "${scripts}/bin/hdmi-audio";
      executable = true;
    };
    ".local/bin/work_flow" = {
      source = "${scripts}/bin/work_flow";
      executable = true;
    };
  };
}
