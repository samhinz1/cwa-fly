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
if [ "$$" -eq 1 ]; then
  exec /init "$@"
else
  exec unshare --pid --fork --mount-proc /init "$@"
fi
