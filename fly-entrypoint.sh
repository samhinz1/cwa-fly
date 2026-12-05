#!/bin/sh
# Fly.io runs its own init as PID 1 and execs the image entrypoint as a
# child, but s6-overlay (/init) refuses to run unless it is PID 1:
#   s6-overlay-suexec: fatal: can only run as pid 1
# Give /init its own PID namespace so it is PID 1 inside it.
# Pattern from Fly community (community.fly.io/t/is-it-possible-to-use-my-own-init/12082):
#   if [ $$ -eq 1 ]; then exec /init "$@"; else exec unshare --fork --pid --mount-proc /init "$@"; fi
# CWA needs the full s6 boot (cwa-init, svc-calibre-web-automated,
# cwa-ingest-service, metadata-change-detector, etc.), so a direct
# binary bypass like Jackett's will not work — /init must run.
#
# FLY VOLUME FIX 2026-12-05: Fly allows only ONE volume mount, mounted
# at /config, but CWA's UI fixes the library at /calibre-library and
# the ingest folder at /cwa-book-ingest (both read-only in the UI, set
# by the deployment, not the UI). Point both at folders inside the
# persistent /config volume with symlinks, so books survive redeploys.
# If the image's own /calibre-library already holds a metadata.db,
# move its contents into the persistent folder first so nothing is lost.
mkdir -p /config/calibre-library /config/cwa-book-ingest
for pair in "/calibre-library /config/calibre-library" "/cwa-book-ingest /config/cwa-book-ingest"; do
  set -- $pair
  link="$1"; target="$2"
  if [ -L "$link" ]; then
    ln -sfn "$target" "$link"
  elif [ -d "$link" ]; then
    if [ "$(ls -A "$link" 2>/dev/null)" ]; then
      cp -a "$link/." "$target/" 2>/dev/null
    fi
    rm -rf "$link"
    ln -sfn "$target" "$link"
  else
    ln -sfn "$target" "$link"
  fi
done
if [ "$$" -eq 1 ]; then
  exec /init "$@"
else
  exec unshare --pid --fork --mount-proc /init "$@"
fi
