#!/usr/bin/env bash

if [ "$(hyprctl getoption animations:enabled -j | jq -r '.bool // (.int == 1)')" = "true" ]; then
    hyprctl eval 'hl.config({ animations = { enabled = false } })'
else
    hyprctl eval 'hl.config({ animations = { enabled = true } })'
fi
