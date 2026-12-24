#!/usr/bin/env bash
# Fail when the synapse chart renders an `acme` key with default values, or
# its NOTES.txt still points at the AX_ACME settings. Synapse 0.9.0 removed its embedded ACME client: any
# proxy.acme key is warned about as removed, and `enabled: true` refuses to
# start. Certificates come from proxy.certificates (cert-manager or certbot).
set -euo pipefail

root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
rendered=$(helm template release-name "$root/charts/synapse")
notes=$(cat "$root/charts/synapse/templates/NOTES.txt")
out=$(printf '%s\n%s\n' "$rendered" "$notes")

if hits=$(printf '%s\n' "$out" | grep -n -i -E '(^|[^a-z_])acme:|AX_ACME|AX_TLS_MODE'); then
  echo "synapse chart still carries ACME settings:" >&2
  printf '%s\n' "$hits" >&2
  exit 1
fi
echo "no ACME settings in the default synapse render or NOTES.txt"
