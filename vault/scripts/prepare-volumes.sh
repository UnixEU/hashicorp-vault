#!/bin/sh
# =============================================================================
# Prepare bind-mounted host directories for Vault.
# This runs as a short-lived init container before cert generation and Vault.
# =============================================================================
set -eu

VAULT_UID="${VAULT_UID:-100}"
VAULT_GID="${VAULT_GID:-100}"

safe_chown() {
  chown "$@" 2>/dev/null || true
}

ensure_dir() {
  dir="$1"
  mode="$2"

  mkdir -p "${dir}"
  chmod "${mode}" "${dir}"
  safe_chown "${VAULT_UID}:${VAULT_GID}" "${dir}"
}

echo "[init-volumes] Preparing Vault directories for UID:GID ${VAULT_UID}:${VAULT_GID}"

ensure_dir /vault/data 700
ensure_dir /vault/logs 700
ensure_dir /certs 700

safe_chown -R "${VAULT_UID}:${VAULT_GID}" /vault/data /vault/logs /certs

for crt in /certs/*.crt; do
  [ -e "${crt}" ] || continue
  chmod 644 "${crt}"
done

for key in /certs/*.key; do
  [ -e "${key}" ] || continue
  chmod 640 "${key}"
done

if [ -f /certs/ca.key ]; then
  chmod 600 /certs/ca.key
fi

echo "[init-volumes] Volume preparation complete."
