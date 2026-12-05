# Wrapper image for Calibre-Web Automated on Fly.io.
# The stock image's /init is s6-overlay, which refuses to run unless it
# is PID 1, but Fly runs its own init as PID 1. This wrapper replaces
# the entrypoint with a small script that re-execs /init inside a new
# PID namespace (unshare --pid --fork --mount-proc), where /init is PID 1.
# All CWA files, s6 services, env vars and volumes are unchanged.
FROM crocodilestick/calibre-web-automated:latest
COPY fly-entrypoint.sh /usr/local/bin/fly-entrypoint.sh
RUN chmod +x /usr/local/bin/fly-entrypoint.sh
ENTRYPOINT ["/usr/local/bin/fly-entrypoint.sh"]
