#!/usr/bin/env bash
set -euo pipefail

echo "=========================================="
echo "   LINUX SERVER HARDENING AUDIT REPORT    "
echo "=========================================="
echo "Host: $(hostname) | Date: $(date -u '+%Y-%m-%d %H:%M UTC')"
echo ""

SCORE=0
TOTAL=4

# 1. Check /etc/shadow permissions
SHADOW_PERMS=$(stat -c "%a" /etc/shadow 2>/dev/null || echo "unknown")
if [[ "$SHADOW_PERMS" == "640" || "$SHADOW_PERMS" == "600" || "$SHADOW_PERMS" == "0" ]]; then
    echo "[PASS] /etc/shadow permissions are secure ($SHADOW_PERMS)"
    ((SCORE++))
else
    echo "[FAIL] /etc/shadow permissions are too open ($SHADOW_PERMS)"
fi

# 2. Check UFW Firewall status
if command -v ufw >/dev/null 2>&1; then
    UFW_STATUS=$(sudo -n ufw status 2>/dev/null | head -n 1 || echo "inactive/unprivileged")
    if [[ "$UFW_STATUS" == *"active"* && "$UFW_STATUS" != *"inactive"* ]]; then
        echo "[PASS] UFW Firewall is active"
        ((SCORE++))
    else
        echo "[WARN] UFW Firewall is inactive or requires sudo check"
    fi
else
    echo "[WARN] UFW Firewall is not installed"
fi

# 3. Check SSH Root Login configuration
SSHD_CONFIG="/etc/ssh/sshd_config"
if [[ -f "$SSHD_CONFIG" ]]; then
    if grep -Eq "^PermitRootLogin\s+no" "$SSHD_CONFIG"; then
        echo "[PASS] SSH direct root login is disabled"
        ((SCORE++))
    else
        echo "[FAIL] SSH direct root login is not explicitly disabled"
    fi
else
    echo "[PASS] SSH server (sshd) is not installed (reduced attack surface)"
    ((SCORE++))
fi

# 4. Check for world-writable files in /etc
WW_COUNT=$(find /etc -maxdepth 2 -type f -perm -002 2>/dev/null | wc -l)
if [[ "$WW_COUNT" -eq 0 ]]; then
    echo "[PASS] No world-writable configuration files found in /etc"
    ((SCORE++))
else
    echo "[FAIL] Found $WW_COUNT world-writable files in /etc"
fi

echo ""
echo "------------------------------------------"
echo "Final Security Hardening Score: $SCORE / $TOTAL"
echo "------------------------------------------"
