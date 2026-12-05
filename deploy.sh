#!/bin/bash
# Deploy Calibre-Web Automated to Fly.io (org personal, region iad).
# CORRECTION 2026-12-04: flyctl orgs list shows only the personal org for
# samhinz@live.com — samhinz-live-com does not exist for this login, and the
# existing apps bustaudiobooks-hdaqhq / docker-jackett are personal-owned.
# PREREQUISITE: flyctl must be logged in first, and the wrapper image must
# already exist at ghcr.io/samhinz1/cwa-fly:latest (built by GitHub Actions
# in the samhinz1/cwa-fly repo on every push to main).
# Do NOT add a card or buy anything. Smallest machine, 1GB RAM, single 3GB volume.
# BUILD 2026-12-05: do NOT use `flyctl deploy --remote-only` — Fly's builders
# cannot build this image on the $1 trial (Depot builder TLS handshake timeout;
# legacy builder needs a spare machine while the trial is at 3/3). This script
# now deploys the prebuilt GitHub image instead, which needs no builder.
set -e
export PATH="$HOME/.fly/bin:$PATH"
cd "$(dirname "$0")"

APP="${1:-calibre-web-automated}"
IMAGE="${2:-ghcr.io/samhinz1/cwa-fly:latest}"

# App and volume already exist; create only if missing (guards, not remakes).
flyctl apps create "$APP" --org personal || echo "app may already exist, continuing"

# FLY LIMIT: one volume per machine. Single 3GB volume at /config; the
# library and ingest folders live inside it (see fly.toml header).
if flyctl volumes list -a "$APP" 2>/dev/null | grep -q "cwa_config"; then
  echo "cwa_config volume already exists, skipping creation"
else
  flyctl volumes create cwa_config --region iad --size 3 --yes -a "$APP"
fi

flyctl deploy --config fly.toml -a "$APP" --image "$IMAGE"

echo "--- status ---"
flyctl status -a "$APP"
flyctl logs -a "$APP" 2>/dev/null | tail -30
echo "Live URL should be: https://$APP.fly.dev"
echo "Default login (from CWA README, CHANGE IT after first login): admin / admin123"
