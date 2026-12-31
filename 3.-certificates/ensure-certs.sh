#!/bin/bash
# -------------------------------------------------------------------
# Make sure the local TLS material and Secret manifests exist.
# Generates a NEW key/certificate only if they are missing, so every
# user gets their own lab key (keys are never committed to git).
# -------------------------------------------------------------------
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

if [ ! -f "$SCRIPT_DIR/server.key" ] || [ ! -f "$SCRIPT_DIR/server.crt" ]; then
  echo "==> TLS key/certificate not found: generating a new lab certificate..."
  "$SCRIPT_DIR/generate.sh"
fi

SECRETS=(
  "$ROOT_DIR/7.-k8s-manifests/server-app-1.0.0/secret-tls.yaml"
  "$ROOT_DIR/7.-k8s-manifests/server-app-1.0.0/server-backend-ca.yaml"
  "$ROOT_DIR/7.-k8s-manifests/client-app-1.0.0/client-secret.yaml"
)
for f in "${SECRETS[@]}"; do
  # Render if missing or older than the certificate (e.g. after make certs)
  if [ ! -f "$f" ] || [ "$SCRIPT_DIR/server.crt" -nt "$f" ]; then
    "$SCRIPT_DIR/render-secrets.sh"
    break
  fi
done
