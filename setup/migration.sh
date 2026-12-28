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
