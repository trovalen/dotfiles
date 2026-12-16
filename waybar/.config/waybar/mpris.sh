#!/bin/bash

pango_escape() {
    echo "$1" \
        | sed 's/&/\&amp;/g' \
        | sed 's/</\&lt;/g' \
        | sed 's/>/\&gt;/g' \
        | sed "s/'/\&apos;/g" \
        | sed 's/"/\&quot;/g'
}

status=$(playerctl status 2>/dev/null)
title=$(playerctl metadata title 2>/dev/null)
artist=$(playerctl metadata artist 2>/dev/null)
album=$(playerctl metadata album 2>/dev/null)

icon_playing=""
icon_paused=""
icon_stopped=""

if [ "$status" = "Playing" ]; then
    icon="$icon_playing"
elif [ "$status" = "Paused" ]; then
    icon="$icon_paused"
else
    icon="$icon_stopped"
fi

short_title="$title"
if [ ${#title} -gt 22 ]; then
    short_title="${title:0:21}..."
fi

if [ -n "$title" ]; then
    text=$(pango_escape "$icon $short_title")
    tooltip_line1=$(pango_escape "${title} • ${artist}")
    tooltip_line2=$(pango_escape "$album")
    jq -cn \
        --arg text "$text" \
        --arg l1 "$tooltip_line1" \
        --arg l2 "$tooltip_line2" \
        '{text:$text, tooltip:($l1 + "\n\n" + $l2)}'
else
    text=$(pango_escape "No media")
    jq -cn --arg text "$text" --arg tooltip "No player active" '{text:$text,tooltip:$tooltip}'
fi
