#!/bin/bash

profile=$(powerprofilesctl get)

icon_power_saver="󰾆"
icon_balanced="󰾅"
icon_performance="󰓅"

case "$profile" in
    power-saver)
        jq -cn --arg text "$icon_power_saver" --arg tooltip "Power Saver" '{text:$text,tooltip:$tooltip}'
        ;;
    balanced)
        jq -cn --arg text "$icon_balanced" --arg tooltip "Balanced" '{text:$text,tooltip:$tooltip}'
        ;;
    performance)
        jq -cn --arg text "$icon_performance" --arg tooltip "Performance" '{text:$text,tooltip:$tooltip}'
        ;;
esac
