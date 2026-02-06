#!/usr/bin/env bash
# Complete Enhanced Sway Status Script - 30s Updates + Audio/Bluetooth
# T480 ThinkPad | Right-to-Left Flow | Auto-Recovery

set -euo pipefail

# Configuration - Use template variables with fallbacks
UPDATE_INTERVAL=30
TIMEZONE="America/Los_Angeles"
ICON_BATTERY="🔋"
ICON_ETHERNET="🌐"
ICON_WIFI="📶"
ICON_MEMORY="💾"
ICON_UPTIME="⏱️"
ICON_DATE="📅"

# Audio and Bluetooth configuration
ICON_AUDIO="🔊"
ICON_AUDIO_MUTED="🔇"
ICON_BLUETOOTH="🔵"

# System paths
BAT0_FILE="/sys/class/power_supply/BAT0/capacity"
BAT1_FILE="/sys/class/power_supply/BAT1/capacity"
AC_FILE="/sys/class/power_supply/AC/online"
ETH_INTERFACE="enp0s31f6"
WIFI_INTERFACE="wlp3s0"

# Status component functions
get_battery_status() {
    local battery_info=""
    local ac_online="0"
    
    # Check AC power status
    if [[ -f "$AC_FILE" ]]; then
        ac_online=$(cat "$AC_FILE" 2>/dev/null || echo "0")
    fi
    
    # If AC is connected or no batteries available, show AC
    if [[ "$ac_online" == "1" ]] || ! [[ -f "$BAT0_FILE" ]]; then
        battery_info="$ICON_BATTERY AC"
        echo "$battery_info"
        return
    fi
    
    # Read battery capacities
    local bat0_capacity=""
    local bat1_capacity=""
    
    if [[ -f "$BAT0_FILE" ]]; then
        bat0_capacity=$(cat "$BAT0_FILE" 2>/dev/null || echo "0")
    fi
    
    if [[ -f "$BAT1_FILE" ]]; then
        bat1_capacity=$(cat "$BAT1_FILE" 2>/dev/null || echo "0")
        battery_info="$ICON_BATTERY ${bat0_capacity}%+${bat1_capacity}%"
    else
        battery_info="$ICON_BATTERY ${bat0_capacity}%"
    fi
    
    echo "$battery_info"
}

get_network_status() {
    local network_display="No Connection"
    
    # Priority 1: Ethernet
    if ip link show "$ETH_INTERFACE" 2>/dev/null | grep -q "state UP"; then
        network_display="$ICON_ETHERNET eth"
        echo "$network_display"
        return
    fi
    
    # Priority 2: WiFi
    if ip link show "$WIFI_INTERFACE" 2>/dev/null | grep -q "state UP"; then
        local wifi_ssid=$("/usr/bin/nmcli" -t -f NAME connection show --active 2>/dev/null | head -1 | sed 's/|/ /g' || echo "WiFi")
        wifi_ssid=$(echo "$wifi_ssid" | sed 's/[^a-zA-Z0-9 ]//g' | head -c 15)
        network_display="$ICON_WIFI ${wifi_ssid}"
        echo "$network_display"
        return
    fi
    
    echo "$network_display"
}

get_memory_status() {
    local mem_info=""
    
    if command -v "/usr/bin/free" >/dev/null 2>&1; then
        mem_info=$("/usr/bin/free" -h 2>/dev/null | grep "^Mem:" | awk '{print $3"/"$2}' | tr -d 'iG' || echo "ERR")
        echo "$ICON_MEMORY ${mem_info}"
    else
        echo "$ICON_MEMORY ERR"
    fi
}

get_uptime_status() {
    local uptime_info=""
    
    if command -v "/usr/bin/uptime" >/dev/null 2>&1; then
        # Try pretty format first
        if "/usr/bin/uptime" --pretty >/dev/null 2>&1; then
            uptime_info=$("/usr/bin/uptime" --pretty 2>/dev/null | sed 's/up //' | sed 's/,//g' | sed 's/ days/d/' | sed 's/ day/d/' | sed 's/ hours/h/' | sed 's/ hour/h/' | sed 's/ minutes/m/' | sed 's/ minute/m/' || echo "ERR")
        else
            # Fallback to basic format
            uptime_info=$("/usr/bin/uptime" 2>/dev/null | awk '{print $3,$4}' | sed 's/,//' | sed 's/:/h/' | sed 's/:/m/' || echo "ERR")
        fi
        echo "$ICON_UPTIME $uptime_info"
    else
        echo "$ICON_UPTIME ERR"
    fi
}

get_time_status() {
    local current_time=""
    
    if command -v "/usr/bin/date" >/dev/null 2>&1; then
        current_time=$(TZ="$TIMEZONE" "/usr/bin/date" "+%Y-%m-%d %H:%M" 2>/dev/null || echo "ERR")
        echo "$ICON_DATE $current_time"
    else
        echo "$ICON_DATE ERR"
    fi
}

# NEW: Audio status function
get_audio_status() {
    local audio_info=""
    
    if command -v "/usr/bin/pactl" >/dev/null 2>&1; then
        # Get default sink and volume
        local sink=$("/usr/bin/pactl" get-default-sink 2>/dev/null || echo "")
        if [ -n "$sink" ]; then
            local volume=$("/usr/bin/pactl" get-sink-volume "$sink" 2>/dev/null | grep "Volume:" | awk '{print $5}' | tr -d '%' 2>/dev/null || echo "0")
            local is_muted=$("/usr/bin/pactl" get-sink-mute "$sink" 2>/dev/null | grep -E "Mute:" | awk '{print $2}' 2>/dev/null || echo "no")
            
            if [ "$is_muted" = "yes" ]; then
                audio_info="$ICON_AUDIO_MUTED"
            else
                audio_info="$ICON_AUDIO ${volume}%"
            fi
        else
            audio_info="$ICON_AUDIO ERR"
        fi
        
        echo "$audio_info"
    else
        echo "$ICON_AUDIO ERR"
    fi
}

# NEW: Bluetooth status function
get_bluetooth_status() {
    local bt_info=""
    local attempt_count=0
    local max_attempts=5
    
    while [ $attempt_count -lt $max_attempts ]; do
        if command -v "/usr/bin/bluetoothctl" >/dev/null 2>&1; then
            # Check if bluetooth is on and get connected devices
            local power_state=$("/usr/bin/bluetoothctl" show 2>/dev/null | grep "Powered:" | awk '{print $2}' || echo "no")
            
            if [ "$power_state" = "yes" ]; then
                # Get connected devices
                local device_count=$("/usr/bin/bluetoothctl" devices Paired 2>/dev/null | grep -c "Device:" 2>/dev/null || echo "0")
                
                if [ "$device_count" -gt 0 ] 2>/dev/null; then
                    # Get device names (limit to first 2 to keep it compact)
                    local devices=$("/usr/bin/bluetoothctl" devices Paired 2>/dev/null | grep "Device:" | head -2 | awk -F': ' '{print $2}' | sed 's/^ *//' | tr '\n' ',' | sed 's/,$//')
                    if [ -n "$devices" ]; then
                        bt_info="$ICON_BLUETOOTH[$devices]"
                    else
                        bt_info="$ICON_BLUETOOTH($device_count)"
                    fi
                else
                    bt_info="$ICON_BLUETOOTH Off"
                fi
            else
                bt_info="$ICON_BLUETOOTH Off"
            fi
            
            # Success - exit loop
            break
        else
            # Command failed, try again
            attempt_count=$((attempt_count + 1))
            sleep 1
        fi
    done
    
    # If all attempts failed
    if [ $attempt_count -eq $max_attempts ]; then
        bt_info="$ICON_BLUETOOTH ERR"
    fi
    
    echo "$bt_info"
}

# Main loop with right-to-left flow
while true; do
    # Build status bar components
    time_part=$(get_time_status)
    battery_part=$(get_battery_status)
    network_part=$(get_network_status)
    audio_part=$(get_audio_status)
    bluetooth_part=$(get_bluetooth_status)
    memory_part=$(get_memory_status)
    uptime_part=$(get_uptime_status)
    
    # Format: [📅 2026-02-05 06:18 🔋 AC 🌐 eth 🔊 75% 🔵(2) 💾 16G/31G ⏱️ 19h 45m]
    printf "[%s %s %s %s %s %s %s]\n" "$time_part" "$battery_part" "$network_part" "$audio_part" "$bluetooth_part" "$memory_part" "$uptime_part"
    
    sleep "$UPDATE_INTERVAL"
done