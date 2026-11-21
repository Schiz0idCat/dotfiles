{
  ...
}:
{
  # Wrapper de sesión: greetd no hereda el PATH de Home Manager.
  environment.etc."greetd/start-hyprland" = {
    mode = "0755";
    text = ''
      #!/bin/sh
      export PATH="$HOME/.local/state/nix/profile/bin:$HOME/.nix-profile/bin:$HOME/.local/state/nix/profiles/home-manager/bin:$HOME/.local/bin:/usr/local/bin:/usr/bin:/bin"
      export XDG_DATA_DIRS="$HOME/.local/share:$HOME/.local/state/nix/profile/share:$HOME/.nix-profile/share:/usr/local/share:/usr/share"
      export XDG_CURRENT_DESKTOP=Hyprland
      export XDG_SESSION_DESKTOP=Hyprland
      export XDG_SESSION_TYPE=wayland
      exec /usr/bin/start-hyprland
    '';
  };

  environment.etc."greetd/config.toml".text = ''
    [terminal]
    vt = 1

    [default_session]
    command = "tuigreet --time --theme 'container=black;border=blue;prompt=orange;input=orange;time=yellow;action=cyan;button=yellow;text=white;greet=orange' --cmd /etc/greetd/start-hyprland"
    user = "greeter"
  '';
}
