#!/bin/bash

harden_system() {
    # H-01 : Mise à jour
    apt-get update -qq
    local upgrade_out
    upgrade_out=$(DEBIAN_FRONTEND=noninteractive apt-get upgrade -y)
    if echo "$upgrade_out" | grep -q "0 upgraded"; then
        audit_log "WARN" "Package updates skipped (already up to date)."
    else
        audit_log "INFO" "System packages upgraded."
    fi

    # H-02 : Suppression du bloatware
    if DEBIAN_FRONTEND=noninteractive apt-get purge -y telnet ftp netcat-traditional >/dev/null 2>&1; then
        apt-get autoremove -y >/dev/null 2>&1
        audit_log "INFO" "Removed: telnet, ftp, netcat-traditional."
    else
        audit_log "ERROR" "Failed to remove insecure packages."
    fi

    # H-03 : Outils de sécurité
    if DEBIAN_FRONTEND=noninteractive apt-get install -y auditd fail2ban >/dev/null 2>&1; then
        audit_log "INFO" "Installed: auditd, fail2ban."
    else
        audit_log "ERROR" "Failed to install auditd and fail2ban."
    fi
}