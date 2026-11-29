#!/bin/sh
# Load colors-hyprlock.conf as shell variables: background, foreground, color1, color2.
# Sourced by the Hyprlock widgets; do not run directly.

load_hyprlock_colors() {
	local conf line key rgb r rest g b hex
	conf="${HYPRLOCK_COLORS_CONF:-$HOME/.config/hypr/colors/colors-hyprlock.conf}"
	while IFS= read -r line; do
		case "$line" in
			'$'*' = rgb('* | '$'*' = rgba('*)
				key=${line%% = *}
				key=${key#\$}
				rgb=${line#*rgb}
				rgb=${rgb#a}
				rgb=${rgb#(}
				rgb=${rgb%)}
				r=${rgb%%,*}
				rest=${rgb#*,}
				g=${rest%%,*}
				b=${rest#*,}
				b=${b%%,*}
				hex=$(printf '#%02x%02x%02x' "$r" "$g" "$b")
				case "$key" in
					background) background=$hex ;;
					foreground) foreground=$hex ;;
					color1) color1=$hex ;;
					color2) color2=$hex ;;
				esac
				;;
		esac
	done <"$conf"
}

load_hyprlock_colors
