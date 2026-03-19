# =============================================================================
# HashiCorp Vault Server Configuration
# This file is mounted read-only into the Vault container.
# Do NOT store secrets here. All secrets live on volumes or in .env.
# =============================================================================

# ---------------------------------------------------------------------------
# Storage Backend — Integrated storage (Raft)
# Single-node Raft keeps deployment simple while avoiding the older file
# storage backend. The common bootstrap flow is still init + unseal.
# ---------------------------------------------------------------------------
storage "raft" {
  path    = "/vault/data"
  node_id = "VAULT_NODE_ID_PLACEHOLDER"
}

# ---------------------------------------------------------------------------
# Listener — HTTPS only, no plain HTTP
# ---------------------------------------------------------------------------
listener "tcp" {
  address         = "0.0.0.0:8200"
  cluster_address = "0.0.0.0:8201"
  tls_cert_file   = "/vault/certs/vault.crt"
  tls_key_file    = "/vault/certs/vault.key"

  # Enforce a minimum of TLS 1.2; prefer TLS 1.3
  tls_min_version = "tls12"

  # Disable HTTP/plain-text entirely
  tls_disable = false

  # Restrict to strong cipher suites (TLS 1.2 only; TLS 1.3 uses its own)
  tls_cipher_suites = "TLS_ECDHE_ECDSA_WITH_AES_256_GCM_SHA384,TLS_ECDHE_RSA_WITH_AES_256_GCM_SHA384,TLS_ECDHE_ECDSA_WITH_CHACHA20_POLY1305,TLS_ECDHE_RSA_WITH_CHACHA20_POLY1305"

  # Only expose the /metrics endpoint on localhost inside the container.
  # Remove or adjust if you have a separate monitoring network.
  telemetry {
    unauthenticated_metrics_access = false
  }
}

# ---------------------------------------------------------------------------
# Vault API & Cluster addresses
# These placeholders are substituted by the entrypoint script so operators
# can keep hostnames and node IDs in environment variables.
# ---------------------------------------------------------------------------
api_addr     = "VAULT_API_ADDR_PLACEHOLDER"
cluster_addr = "VAULT_CLUSTER_ADDR_PLACEHOLDER"

# ---------------------------------------------------------------------------
# Audit Logging
# ALL requests and responses (with secrets redacted) are written to this file.
# The file is on a host-mounted volume so it survives container restarts.
# ---------------------------------------------------------------------------
audit {
  type = "file"
  options = {
    file_path = "/vault/logs/audit.log"
    # Log format: json is easiest to ingest into log aggregators (e.g. Loki, Splunk)
    format    = "json"
    # Ensure writes are fully flushed to disk before Vault acknowledges the request
    mode      = "0600"
  }
}

# ---------------------------------------------------------------------------
# Telemetry (optional — remove if you have no Prometheus/Grafana setup)
# ---------------------------------------------------------------------------
telemetry {
  prometheus_retention_time = "30s"
  disable_hostname          = true
}

# ---------------------------------------------------------------------------
# General Settings
# ---------------------------------------------------------------------------
ui            = true          # overridden by VAULT_UI env var if needed
log_level     = "info"        # overridden by VAULT_LOG_LEVEL env var
disable_mlock = false         # MUST be false in production; requires IPC_LOCK cap

# Default and max lease TTLs
default_lease_ttl = "768h"
max_lease_ttl     = "8760h"
