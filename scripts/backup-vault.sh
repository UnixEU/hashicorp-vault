#!/bin/sh
# Create a filesystem backup of Vault data, logs, and certificates.
set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
REPO_ROOT=$(CDPATH= cd -- "${SCRIPT_DIR}/.." && pwd)

cd "${REPO_ROOT}"

if [ -f ./.env ]; then
  set -a
  # shellcheck disable=SC1091
  . ./.env
  set +a
fi

VAULT_DATA_DIR="${VAULT_DATA_DIR:-./vault-data}"
VAULT_LOGS_DIR="${VAULT_LOGS_DIR:-./vault-logs}"
VAULT_CERTS_DIR="${VAULT_CERTS_DIR:-./vault-certs}"
BACKUP_DIR="${BACKUP_DIR:-./backups}"
TIMESTAMP=$(date +"%Y%m%d-%H%M%S")
ARCHIVE_PATH="${1:-${BACKUP_DIR}/vault-backup-${TIMESTAMP}.tar.gz}"

mkdir -p "${BACKUP_DIR}"

docker compose stop vault >/dev/null
tar -czf "${ARCHIVE_PATH}" "${VAULT_DATA_DIR}" "${VAULT_LOGS_DIR}" "${VAULT_CERTS_DIR}"
docker compose start vault >/dev/null

echo "Backup written to ${ARCHIVE_PATH}"
