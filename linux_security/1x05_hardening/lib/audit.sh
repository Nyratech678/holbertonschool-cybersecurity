#!/bin/bash

AUDIT_ENTRIES=()
ERROR_COUNT=0

audit_log() {
    local level="$1"
    local message="$2"

    AUDIT_ENTRIES+=("[$level] $message")
    log "[$level] $message"

    if [[ "$level" == "ERROR" ]]; then
        ((ERROR_COUNT++))
    fi
}

generate_audit_report() {
    local report_file="./audit_report.txt"
    local timestamp
    timestamp=$(date "+%Y-%m-%d %H:%M:%S")
    local status="PASS"

    if [[ "$ERROR_COUNT" -gt 0 ]]; then
        status="FAIL"
    fi

    {
        echo "==============================================="
        echo " HARDENING AUDIT REPORT - $timestamp"
        echo "==============================================="
        echo ""
        for entry in "${AUDIT_ENTRIES[@]}"; do
            echo "$entry"
        done
        echo ""
        echo "==============================================="
        echo " COMPLIANCE STATUS: $status"
        echo "==============================================="
    } > "$report_file"
}