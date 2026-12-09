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

# Function to check the integrity of the files and restore them if they have been modified(task 2)
check_integrity() {
    for file in "${FILES_TO_WATCH[@]}"; do
        gold="/var/backups/sentinel/$(basename "$file").gold"
        hash_live=$(md5sum "$file" | awk '{print $1}')
        hash_gold=$(md5sum "$gold" | awk '{print $1}')

        if [ "$hash_live" = "$hash_gold" ]; then
            echo "OK: $file integrity verified"
        else
            cp "$gold" "$file" && echo "FIXED: Restored $file"
        fi
    done
}

# Main script execution
check_services
check_integrity