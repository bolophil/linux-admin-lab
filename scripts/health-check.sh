#!/usr/bin/env bash
#
# health-check.sh - Basic system health summary
#

set -euo pipefail

echo "====================================="
echo " Linux Admin Lab - Health Check"
echo " Hostname : $(hostname)"
echo " Date     : $(date)"
echo "====================================="
echo

# Uptime / load
echo "---- Uptime & Load ----"
uptime
echo

# CPU info
echo "---- CPU Info ----"
if command -v lscpu >/dev/null 2>&1; then
    lscpu | grep -E 'Model name|^CPU\(s\):'
else
    grep -E 'model name|cpu cores' /proc/cpuinfo | head -n 5
fi
echo

# Memory
echo "---- Memory (free -h) ----"
free -h || echo "free command not available"
echo

# Disk usage
echo "---- Disk Usage (df -h) ----"
df -hT -x tmpfs -x devtmpfs
echo

# Top processes by memory
echo "---- Top 5 Processes by Memory ----"
ps aux --sort=-%mem | head -n 6
echo

# Important services (tweak as needed)
SERVICES=(
  sshd
  chronyd
  systemd-journald
)

echo "---- Service Status ----"
for svc in "${SERVICES[@]}"; do
    if systemctl list-unit-files | grep -q "^${svc}.service"; then
        systemctl is-active "${svc}.service" >/dev/null 2>&1
        status=$?
        if [[ $status -eq 0 ]]; then
            echo "OK     - ${svc}.service is active"
        else
            echo "WARN   - ${svc}.service is NOT active"
        fi
    else
        echo "INFO   - ${svc}.service not found on this system"
    fi
done
echo

# Package updates summary (best effort)
echo "---- Package Updates (best effort) ----"
if command -v apt >/dev/null 2>&1; then
    echo "Debian/Ubuntu detected - showing upgradable packages count:"
    apt list --upgradable 2>/dev/null | tail -n +2 | wc -l | xargs echo "Upgradable packages:"
elif command -v dnf >/dev/null 2>&1; then
    echo "RHEL/Fedora family detected - showing available updates:"
    dnf check-update --quiet || true
elif command -v yum >/dev/null 2>&1; then
    echo "RHEL/CentOS with yum - showing available updates:"
    yum check-update || true
else
    echo "Package manager not detected or not supported in this script."
fi

echo
echo "Health check completed."
