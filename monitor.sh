#!/bin/bash

# Load config
CONFIG_DIR="/opt/uhcmon/config"
source "$CONFIG_DIR/config.env"

echo "[ MONITOR STARTED AT $(date) ]" >> "$LOG_DIRECTORY/uhcmon.log"

while true; do
    # Convert milliseconds to seconds
    timeout_sec=$((TOLERANCE / 1000))
    
    # Using curl send a request to the server
    http_code=$(curl -s -o /dev/null -w "%{http_code}" \
              --max-time "$timeout_sec" http://localhost:$PORT 2>/dev/null)
    
    if [ "$http_code" = "200" ]; then
        # Healthy
        sleep "$CHECK_INTERVAL"
        continue
    fi
    
    # Unhealthy - log failure
    echo "[ HEALTHCHECK FAILED AT $(date) WITH HTTP CODE: ${http_code} ]" \
         >> "$LOG_DIRECTORY/uhcmon.log"
    
    # Restart the greeter service
    echo "[ GREETER SERVICE RESTARTED AT $(date) ]" >> \
         "$LOG_DIRECTORY/uhcmon.log"
    systemctl restart uhcmon-greeter.service
    
    sleep "$CHECK_INTERVAL"
done