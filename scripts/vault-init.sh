#!/bin/sh
# Initialize Vault from the host with any extra CLI flags forwarded through.
set -eu

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
REPO_ROOT=$(CDPATH= cd -- "${SCRIPT_DIR}/.." && pwd)

cd "${REPO_ROOT}"
exec docker compose exec vault vault operator init "$@"
