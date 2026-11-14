#!/bin/sh
# OCI WireGuard A-E diagnostic commands
# Collects a sanitized diagnostic report.
# Does NOT export PrivateKey or PresharedKey.
# Run: sudo sh oci-wg-diagnose.sh

set -u

OUT="${1:-/tmp/oci-wg-report.txt}"

{
  echo "===== OCI WireGuard Diagnostic Report ====="
  date
  echo

  echo "===== A. WireGuard Status ====="
  wg show 2>&1
  echo

  echo "===== B. UDP 51820 Listener ====="
  ss -lunp 2>&1 | grep 51820 || echo "No listener found on UDP 51820"
  echo

  echo "===== C. IPv4 Forwarding ====="
  sysctl net.ipv4.ip_forward 2>&1
  echo

  echo "===== D. Network and NAT ====="
  ip -4 addr 2>&1
  echo
  ip route 2>&1
  echo
  iptables -t nat -S 2>&1
  echo

  echo "===== E. WireGuard Config Summary ====="
  if [ -f /etc/wireguard/wg0.conf ]; then
    grep -E '^\\[|^Address|^ListenPort|^PostUp|^PostDown|^AllowedIPs|^Endpoint' \
      /etc/wireguard/wg0.conf 2>&1
  else
    echo "/etc/wireguard/wg0.conf not found"
  fi
} > "$OUT"

chmod 600 "$OUT"
echo "Diagnostic report saved to: $OUT"
echo "Review the report before sharing it. Do not share private keys or passwords."
