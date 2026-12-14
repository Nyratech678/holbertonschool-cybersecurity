#!/bin/bash

# Vérification des privilèges root
if [[ "$EUID" -ne 0 ]]; then
    echo "[ERROR] This script must be run as root (use sudo)." >&2
    exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LOG_FILE="/var/log/hardening.log"

log() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') - $1" >> "$LOG_FILE"
}

# Chargement de la configuration (racine ou dossier config/)
if [[ -s "$SCRIPT_DIR/harden.cfg" ]]; then
    source "$SCRIPT_DIR/harden.cfg"
else
    echo "[ERROR] Configuration file harden.cfg is missing or empty." >&2
    exit 1
fi

# Chargement des modules
source "$SCRIPT_DIR/lib/audit.sh"
source "$SCRIPT_DIR/lib/network.sh"
source "$SCRIPT_DIR/lib/ssh.sh"
source "$SCRIPT_DIR/lib/identity.sh"
source "$SCRIPT_DIR/lib/system.sh"

# Exécution du durcissement
harden_network
harden_ssh
harden_identity
harden_system

audit_log "INFO" "Hardening procedure completed successfully."

# Génération du rapport final
generate_audit_report