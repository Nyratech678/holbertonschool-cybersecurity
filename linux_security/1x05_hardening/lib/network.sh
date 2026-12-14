#!/bin/bash

harden_network() {
    mkdir -p /etc/hardening

    # N-01 & N-02 : Règles de pare-feu persistantes
    {
        echo "DEFAULT_INPUT=deny"
        echo "DEFAULT_OUTPUT=allow"
        echo "ALLOW_TCP=$SSH_PORT"
        [[ "$ALLOW_HTTP" == "true" ]] && echo "ALLOW_TCP=80"
        [[ "$ALLOW_HTTPS" == "true" ]] && echo "ALLOW_TCP=443"
    } > /etc/hardening/firewall.rules

    # N-03 : Durcissement persistant du noyau
    sed -i '/^net\.ipv4\.ip_forward/d' /etc/sysctl.conf
    echo "net.ipv4.ip_forward = 0" >> /etc/sysctl.conf

    sed -i '/^net\.ipv4\.icmp_echo_ignore_all/d' /etc/sysctl.conf
    echo "net.ipv4.icmp_echo_ignore_all = 1" >> /etc/sysctl.conf

    log "Network hardening applied"
}