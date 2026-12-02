#!/bin/bash
# Reconfigure Suricata pour le labo IDS (Kali -> FortiGate -> Ubuntu/Suricata).
# A lancer sur la VM Ubuntu, avec sudo.
set -euo pipefail

RULES_SRC="$(dirname "$0")/../configs/local.rules"
RULES_DST="/etc/suricata/rules/local.rules"
YAML="/etc/suricata/suricata.yaml"
IFACE="ens37"

if [ "$(id -u)" -ne 0 ]; then
  echo "Lancez ce script avec sudo." >&2
  exit 1
fi

echo "[1/4] Sauvegarde de la configuration actuelle"
cp "$YAML" "${YAML}.bak.$(date +%s)"
cp "$RULES_DST" "${RULES_DST}.bak.$(date +%s)" 2>/dev/null || true

echo "[2/4] Mise a jour de HOME_NET"
sed -i 's|^\(\s*\)HOME_NET:.*|\1HOME_NET: "[192.168.56.0/24,192.168.57.0/24]"|' "$YAML"

echo "[3/4] Installation des regles locales"
cp "$RULES_SRC" "$RULES_DST"

echo "[4/4] Desactivation GRO/LRO et redemarrage de Suricata"
ethtool -K "$IFACE" gro off lro off || echo "Avertissement: ethtool a echoue sur $IFACE"
suricata -T -c "$YAML" -v
systemctl restart suricata
sleep 5
systemctl status suricata --no-pager | head -n 5

echo "Termine. Verifiez les alertes avec: tail -f /var/log/suricata/fast.log"
