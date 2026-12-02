hl.env("XCURSOR_THEME", "capitaine-cursors")
hl.env("XCURSOR_SIZE", "42")
hl.env("HYPRSHOT_DIR", os.getenv("HOME") .. "/Pictures/Screenshots")

-- Match Home Manager's qt.platformTheme for Hyprland-launched Qt apps.
hl.env("QT_QPA_PLATFORMTHEME", "gtk3")
