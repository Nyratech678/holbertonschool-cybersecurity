#!/bin/bash

# 1. Fail-Safe : vérification des privilèges root
if [[ "$EUID" -ne 0 ]]; then
    echo "Error: This script must be run as root." >&2
    exit 1
fi

# 2. Résolution du répertoire du projet
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# 3. Chargement de la configuration
source "$SCRIPT_DIR/config/harden.cfg"

# 4. Fonction de journalisation
log() {
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $1" >> /var/log/hardening.log
}

log "Hardening framework initialized"

# 5. Chargement des bibliothèques
source "$SCRIPT_DIR/lib/network.sh"
source "$SCRIPT_DIR/lib/ssh.sh"
source "$SCRIPT_DIR/lib/identity.sh"
source "$SCRIPT_DIR/lib/system.sh"