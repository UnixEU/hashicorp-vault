#!/bin/sh
# Unseal Vault by passing one or more unseal keys as arguments.
set -eu

if [ "$#" -lt 1 ]; then
  echo "Usage: $0 <unseal-key-1> [unseal-key-2] [unseal-key-3] ..."
  exit 1
fi

SCRIPT_DIR=$(CDPATH= cd -- "$(dirname "$0")" && pwd)
REPO_ROOT=$(CDPATH= cd -- "${SCRIPT_DIR}/.." && pwd)

cd "${REPO_ROOT}"

for key in "$@"; do
  docker compose exec vault vault operator unseal "${key}"
done
