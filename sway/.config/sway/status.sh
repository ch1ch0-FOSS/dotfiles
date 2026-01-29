#!/usr/bin/env bash

# Simple Status Script - Date + Battery Time
# ThinkPad T480 | Clean and Minimal

while true; do
    # Get current time
    current_time=$(TZ="America/Los_Angeles" date "+%a %d %b %H:%M")
    
    # Get battery info
    battery_info=""
    if [[ -f "/sys/class/power_supply/BAT0/capacity" ]]; then
        capacity=$(cat "/sys/class/power_supply/BAT0/capacity" 2>/dev/null)
        battery_info="🔋 ${capacity}%"
    else
        battery_info="🔋 AC"
    fi
    
    # Clean output: battery | time
    printf "%s | %s\n" "$battery_info" "$current_time"
    sleep 30
done