{
  lib,
  stdenvNoCC,
  makeWrapper,
  grim,
  imagemagick,
  playerctl,
  bluez,
  iproute2,
  pulseaudio,
  kitty,
  lazygit,
  opencode,
}:
stdenvNoCC.mkDerivation {
  pname = "hypr-scripts";
  version = "1";

  dontUnpack = true;
  nativeBuildInputs = [ makeWrapper ];

  installPhase = ''
    mkdir -p $out/bin

    install -m755 ${../hypr/scripts/panels.sh} $out/bin/panels.sh
    wrapProgram $out/bin/panels.sh \
      --prefix PATH : ${lib.makeBinPath [ grim imagemagick ]}

    install -m755 ${../hypr/scripts/power.sh} $out/bin/power.sh

    install -m755 ${../hypr/scripts/player.sh} $out/bin/player.sh
    wrapProgram $out/bin/player.sh \
      --prefix PATH : ${lib.makeBinPath [ playerctl ]}

    install -m755 ${../hypr/scripts/bluetooth.sh} $out/bin/bluetooth.sh
    wrapProgram $out/bin/bluetooth.sh \
      --prefix PATH : ${lib.makeBinPath [ bluez ]}

    install -m755 ${../hypr/scripts/network.sh} $out/bin/network.sh
    wrapProgram $out/bin/network.sh \
      --prefix PATH : ${lib.makeBinPath [ iproute2 ]}

    install -m755 ${../extras/scripts/hdmi-audio.sh} $out/bin/hdmi-audio
    wrapProgram $out/bin/hdmi-audio \
      --prefix PATH : ${lib.makeBinPath [ pulseaudio ]}

    install -m755 ${../terminal/kitty/scripts/work_flow.sh} $out/bin/work_flow
    wrapProgram $out/bin/work_flow \
      --prefix PATH : ${lib.makeBinPath [ kitty lazygit opencode ]}
  '';
}
