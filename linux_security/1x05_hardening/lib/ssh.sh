#!/bin/bash

harden_ssh() {
    local ssh_config="/etc/ssh/sshd_config"

    # Configuration du port et des comptes autorisés
    sed -i '/^#\?Port/d' "$ssh_config"
    echo "Port $SSH_PORT" >> "$ssh_config"

    sed -i '/^#\?AllowUsers/d' "$ssh_config"
    echo "AllowUsers $ALLOWED_SSH_USERS" >> "$ssh_config"

    # S-01 : Authentification par clé publique uniquement
    sed -i '/^#\?PasswordAuthentication/d' "$ssh_config"
    echo "PasswordAuthentication no" >> "$ssh_config"

    sed -i '/^#\?PubkeyAuthentication/d' "$ssh_config"
    echo "PubkeyAuthentication yes" >> "$ssh_config"

    # S-02 : Blocage de la connexion directe en root
    sed -i '/^#\?PermitRootLogin/d' "$ssh_config"
    echo "PermitRootLogin no" >> "$ssh_config"

    log "SSH hardening applied"
}