#!/usr/bin/env bash
#
# user-audit.sh - Simple local user audit
#

set -euo pipefail

MIN_UID=1000   # Adjust if your distro uses a different threshold for "normal" users

echo "====================================="
echo " Linux Admin Lab - User Audit"
echo " Hostname : $(hostname)"
echo " Date     : $(date)"
echo "====================================="
echo

printf "%-20s %-8s %-15s %-10s %-10s %-30s\n" "USER" "UID" "SHELL" "SUDO" "SSHKEY" "LAST LOGIN"
printf "%-20s %-8s %-15s %-10s %-10s %-30s\n" "----" "----" "-----" "----" "------" "----------"

# Iterate over human users
awk -F: -v min_uid="$MIN_UID" '$3 >= min_uid && $7 != "/usr/sbin/nologin" && $7 != "/bin/false" {print $1":"$3":"$6":"$7}' /etc/passwd | while IFS=: read -r user uid home shell; do
    # Sudo check (basic - checks sudoers and sudoers.d)
    if sudo grep -RqsE "^[^#]*\b${user}\b" /etc/sudoers /etc/sudoers.d 2>/dev/null; then
        sudo_flag="yes"
    else
        sudo_flag="no"
    fi

    # SSH key check
    if [[ -f "${home}/.ssh/authorized_keys" ]]; then
        ssh_flag="yes"
    else
        ssh_flag="no"
    fi

    # Last login (best effort)
    last_login=$(lastlog -u "$user" 2>/dev/null | awk 'NR==2 {for (i=4; i<=NF; i++) printf $i" "; print ""}')
    last_login=${last_login:-"never"}

    printf "%-20s %-8s %-15s %-10s %-10s %-30s\n" "$user" "$uid" "$shell" "$sudo_flag" "$ssh_flag" "$last_login"
done

echo
echo "Notes:"
echo "- Users included: UID >= ${MIN_UID}, non-nologin shells."
echo "- 'SUDO' column based on entries in /etc/sudoers and /etc/sudoers.d."
echo "- 'SSHKEY' checks for ~/.ssh/authorized_keys."
echo
echo "User audit completed."
