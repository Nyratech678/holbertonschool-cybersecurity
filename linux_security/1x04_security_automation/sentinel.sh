#!/bin/bash

[ -f "sentinel.conf" ] && source sentinel.conf && [ -n "$SERVICES" ] && [ -n "$FILES_TO_WATCH" ] || exit 1

# Function to check if the services are running and restart them if they are not(task 1)
check_services() {
    for svc in "${SERVICES[@]}"; do
        if pgrep -f "$svc" > /dev/null; then
            echo "OK: $svc is running"
        else
            eval "$svc" && echo "FIXED: Restarted $svc" || echo "ERROR: Failed to restart $svc"
        fi
    done
}

check_services