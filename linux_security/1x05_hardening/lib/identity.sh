#!/bin/bash

harden_identity() {
    # I-01 : Durée de validité et complexité des mots de passe
    sed -i "s/^PASS_MAX_DAYS.*/PASS_MAX_DAYS\t$PASS_MAX_DAYS/" /etc/login.defs
    if grep -q "pam_pwquality.so" /etc/pam.d/common-password; then
        sed -i "s/.*pam_pwquality\.so.*/password requisite pam_pwquality.so retry=3 minlen=$PASS_MIN_LEN ucredit=-1 lcredit=-1 dcredit=-1 ocredit=-1/" /etc/pam.d/common-password
    fi

    # I-02 : Verrouillage après échecs de connexion
    sed -i '/^#\? *deny *=/d' /etc/security/faillock.conf
    echo "deny = $FAIL_LOCK_ATTEMPTS" >> /etc/security/faillock.conf

    # I-03 : Suppression des comptes non privilégiés (UID > 1000)
    for user in $(awk -F: '$3 > 1000 && $3 != 65534 {print $1}' /etc/passwd); do
        if ! id -nG "$user" | grep -qwE 'sudo|wheel'; then
            userdel -r "$user"
            log "Removed unauthorized user: $user"
        fi
    done

    # I-04 : Verrouillage du compte root
    passwd -l root

    log "Identity hardening applied"
}