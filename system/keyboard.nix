{
  ...
}:
{
  environment.etc."vconsole.conf".text = ''
    KEYMAP=la-latin1
    XKBLAYOUT=latam
    XKBMODEL=pc105
    XKBOPTIONS=terminate:ctrl_alt_bksp
  '';

  environment.etc."X11/xorg.conf.d/00-keyboard.conf".text = ''
    Section "InputClass"
            Identifier "system-keyboard"
            MatchIsKeyboard "on"
            Option "XkbLayout" "latam"
            Option "XkbModel" "pc105"
            Option "XkbOptions" "terminate:ctrl_alt_bksp"
    EndSection
  '';
}
