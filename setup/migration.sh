#!/usr/bin/env bash

AUTHOR_HOME="/home/nyx"
if [ "$HOME" != "$AUTHOR_HOME" ] && [ -d "$FINAL_TARGET" ]; then
    info "Adjusting home paths for $HOME..."
    grep -rIl --exclude-dir=.git "$AUTHOR_HOME" "$FINAL_TARGET" 2> /dev/null \
        | xargs -r -d '\n' sed -i -E "s#$AUTHOR_HOME([^A-Za-z0-9_.-]|\$)#$HOME\1#g"
fi

DEFAULT_APPS_FILE="$HOME/.cache/catastrophic-default-apps"
if [ -f "$DEFAULT_APPS_FILE" ] && [ -d "$FINAL_TARGET/.config/catastrophic/settings" ]; then
    settings="$FINAL_TARGET/.config/catastrophic/settings"
    while IFS='=' read -r category cmd; do
        [ -n "$cmd" ] || continue
        case "$category" in
            terminal)
                [ "$cmd" = "$(awk 'NR == 1 { print $1 }' "$settings/terminal.sh" 2> /dev/null)" ] || printf '%s' "$cmd" > "$settings/terminal.sh" ;;
            browser)     printf '%s' "$cmd" > "$settings/browser.sh" ;;
            filemanager)
                case "$cmd" in
                    nautilus|dolphin|nemo) printf '%s --new-window' "$cmd" > "$settings/filemanager" ;;
                    *)                     printf '%s' "$cmd" > "$settings/filemanager" ;;
                esac ;;
            editor)      printf '#!/bin/bash\n%s "$@"\n' "$cmd" > "$settings/editor.sh" ;;
        esac
    done < "$DEFAULT_APPS_FILE"
    mkdir -p "$HOME/.cache/catastrophic-applied"
    echo "done" > "$HOME/.cache/catastrophic-applied/default-apps"
    info "Default apps set from what is installed."
fi

theme_color_file="$FINAL_TARGET/.config/catastrophic/settings/theme-color"
if [ -f "$theme_color_file" ] && [ "$(tr -s '[:space:]' ' ' < "$theme_color_file" | sed 's/^ //; s/ $//')" = "#475569 scheme-vibrant" ]; then
    rm -f "$theme_color_file"
    info "Theme colors now follow the wallpaper."
fi

defaults_stamp="$HOME/.cache/catastrophic-applied/default-apps-2"
if [ ! -e "$defaults_stamp" ] && command -v kitty > /dev/null 2>&1 && [ -d "$FINAL_TARGET/.config/catastrophic/settings" ]; then
    settings="$FINAL_TARGET/.config/catastrophic/settings"
    case "$(awk 'NR == 1 { print $1 }' "$settings/terminal.sh" 2> /dev/null)" in
        ""|konsole|alacritty|foot|wezterm|gnome-terminal|xfce4-terminal|xterm)
            printf 'kitty -1 --instance-group catastrophic' > "$settings/terminal.sh"
            info "The terminal is now kitty." ;;
    esac
    case "$(awk 'NR == 1 { print $1 }' "$settings/filemanager" 2> /dev/null)" in
        ""|dolphin|thunar|nemo|pcmanfm)
            command -v nautilus > /dev/null 2>&1 && printf 'nautilus --new-window' > "$settings/filemanager" && info "The file manager is now Nautilus." ;;
    esac
    case "$(awk 'NR == 2 { print $1 }' "$settings/editor.sh" 2> /dev/null)" in
        ""|kate|kwrite|gedit|mousepad)
            command -v gnome-text-editor > /dev/null 2>&1 && printf '#!/bin/bash\ngnome-text-editor "$@"\n' > "$settings/editor.sh" && info "The text editor is now GNOME Text Editor." ;;
    esac
    chmod +x "$settings/terminal.sh" "$settings/filemanager" "$settings/editor.sh" 2> /dev/null
    wallpaper_cache="$HOME/.cache/catastrophic/hyprland-dotfiles/current_wallpaper"
    if [ "$(cat "$wallpaper_cache" 2> /dev/null)" = "$HOME/.config/catastrophic/wallpapers/default.jpg" ]; then
        echo "$HOME/.config/catastrophic/wallpapers/mountain_range.jpg" > "$wallpaper_cache"
        info "The wallpaper is now the mountain one, with its colors."
    fi
    mkdir -p "$(dirname "$defaults_stamp")"
    echo "done" > "$defaults_stamp"
fi

konsole_src="$repo_path/setup/defaults/konsole"
konsole_stamp="$HOME/.cache/catastrophic-applied/konsole"
if [ ! -e "$konsole_stamp" ] && [ -d "$konsole_src" ] && command -v kwriteconfig6 > /dev/null 2>&1 && command -v fish > /dev/null 2>&1; then
    mkdir -p "$HOME/.local/share/konsole" "$(dirname "$konsole_stamp")"
    cp "$konsole_src"/Catastrophic.* "$HOME/.local/share/konsole/"
    [ -f "$HOME/.config/konsolerc" ] && cp -a "$HOME/.config/konsolerc" "$HOME/.config/konsolerc.before-catastrophic"
    kwriteconfig6 --file konsolerc --group "Desktop Entry" --key DefaultProfile Catastrophic.profile
    kwriteconfig6 --file konsolerc --group MainWindow --key MenuBar Disabled
    kwriteconfig6 --file konsolerc --group MainWindow --group "Toolbar mainToolBar" --key Hidden true
    kwriteconfig6 --file konsolerc --group MainWindow --group "Toolbar sessionToolbar" --key Hidden true
    kwriteconfig6 --file konsolerc --group KonsoleWindow --key RemoveWindowTitleBarAndFrame true
    kwriteconfig6 --file konsolerc --group TabBar --key TabBarVisibility ShowTabBarWhenNeeded
    mkdir -p "$HOME/.local/state"
    kwriteconfig6 --file "$HOME/.local/state/konsolestaterc" --group MainWindow --key State "AAAA/wAAAAD9AAAAAQAAAAAAAAAAAAAAAPwCAAAAAvsAAAAiAFEAdQBpAGMAawBDAG8AbQBtAGEAbgBkAHMARABvAGMAawAAAAAA/////wAAAXIA////+wAAABwAUwBTAEgATQBhAG4AYQBnAGUAcgBEAG8AYwBrAAAAAAD/////AAABEQD///8AAAeAAAAEIAAAAAQAAAAEAAAACAAAAAj8AAAAAQAAAAIAAAACAAAAFgBtAGEAaQBuAFQAbwBvAGwAQgBhAHIAAAAAAP////8AAAAAAAAAAAAAABwAcwBlAHMAcwBpAG8AbgBUAG8AbwBsAGIAYQByAAAAAL7/////AAAAAAAAAAA="
    if command -v kitty > /dev/null 2>&1; then
        kwriteconfig6 --file kdeglobals --group General --key TerminalApplication kitty
        kwriteconfig6 --file kdeglobals --group General --key TerminalService kitty.desktop
    fi
    echo "done" > "$konsole_stamp"
    info "Konsole now matches the kitty look."
fi
