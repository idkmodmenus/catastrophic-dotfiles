#!/usr/bin/env bash

if [ -f ~/.cache/gamemode ]; then
    rm ~/.cache/gamemode
    echo ":: ~/.cache/gamemode removed"
fi

rm -f ~/.cache/toggle_animation ~/.cache/catastrophic/hyprland-dotfiles/wallpaper-automation ~/.cache/catastrophic/hyprland-dotfiles/restart-wpauto

if [ -f ~/.config/catastrophic/settings/gamemode-enabled ] && [ ! -f "${XDG_RUNTIME_DIR:-/tmp}/catastrophic-gamemode/active" ]; then
    rm ~/.config/catastrophic/settings/gamemode-enabled
    echo ":: stale gamemode flag removed"
fi
