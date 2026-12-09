#!/bin/bash

# Sentinel Security Automation Script
[ -f "sentinel.conf" ] && source sentinel.conf && [ -n "$SERVICES" ] && [ -n "$FILES_TO_WATCH" ] || exit 1

# Function to log events in JSON format
log() {
    timestamp=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
    printf '{"timestamp": "%s", "component": "%s", "target": "%s", "status": "%s", "details": "%s"}\n' \
        "$timestamp" "$1" "$2" "$3" "$4" >> /var/log/sentinel.log
}

# Check if critical services are running and attempt to restart if not
check_services() {
    for svc in "${SERVICES[@]}"; do
        if pgrep -f "$svc" > /dev/null; then
            echo "OK: $svc is running"
            log "SERVICE" "$svc" "OK" "Service is running"
        else
            if eval "$svc"; then
                echo "FIXED: Restarted $svc"
                log "SERVICE" "$svc" "FIXED" "Restarted service"
            else
                echo "ERROR: Failed to restart $svc"
                log "SERVICE" "$svc" "ALERT" "Failed to restart service"
            fi
        fi
    done
}

# Check integrity of critical files
check_integrity() {
    for file in "${FILES_TO_WATCH[@]}"; do
        gold="/var/backups/sentinel/$(basename "$file").gold"
        hash_live=$(md5sum "$file" | awk '{print $1}')
        hash_gold=$(md5sum "$gold" | awk '{print $1}')

        if [ "$hash_live" = "$hash_gold" ]; then
            echo "OK: $file integrity verified"
            log "INTEGRITY" "$file" "OK" "Integrity verified"
        else
            cp "$gold" "$file"
            echo "FIXED: Restored $file"
            log "INTEGRITY" "$file" "FIXED" "Restored file"
        fi
    done
}

# Check for rogue processes on non-allowed ports
check_ports() {
    for port in $(ss -lntH | awk '{print $4}' | awk -F: '{print $NF}' | sort -u); do
        found=0
        for allowed in "${ALLOWED_PORTS[@]}"; do
            if [ "$port" = "$allowed" ]; then
                found=1
            fi
        done
        if [ "$found" -eq 0 ]; then
            pid=$(ss -lntpH | grep ":$port " | grep -oP 'pid=\K[0-9]+')
            if [ -n "$pid" ]; then
                kill -9 "$pid"
                echo "ALERT: Killed rogue process on port $port"
                log "PORT" "$port" "ALERT" "Killed rogue process"
            fi
        fi
    done
}

# Main execution
check_services
check_integrity
check_ports