#!/usr/bin/env bash
# Builds the sims the app carries from the sims repo and copies them into assets/sims/.
# Usage: tool/update_sims.sh /path/to/skuulabs-sims
# The sims are built unlocked (no SKUU_PASSCODE), because the app opens them offline.
set -euo pipefail
SIMS_REPO="${1:?Give the path to a clone of skuulabs-sims}"
APP_DIR="$(cd "$(dirname "$0")/.." && pwd)"
# One line per sim the app carries. Add a slug here when its experiment page is ready.
SIMS=(pendulum)
for slug in "${SIMS[@]}"; do
  (cd "$SIMS_REPO" && SKUU_PASSCODE= node build.js "$slug")
  cp "$SIMS_REPO/dist/$slug.html" "$APP_DIR/assets/sims/$slug.html"
  echo "Copied $slug.html ($(git -C "$SIMS_REPO" rev-parse --short HEAD))"
done
