# cwa-fly

Fly.io wrapper for Calibre-Web Automated, for Sam's personal Fly account.

## Why this exists

The stock `crocodilestick/calibre-web-automated` image uses s6-overlay,
whose `/init` refuses to run unless it is PID 1. Fly.io runs its own init
as PID 1, so the stock image crash-loops on Fly
(`s6-overlay-suexec: fatal: can only run as pid 1`).

`Dockerfile` builds from the stock image and replaces the entrypoint with
`fly-entrypoint.sh`, which re-execs `/init` inside a new PID namespace
(`unshare --pid --fork --mount-proc`), where `/init` is PID 1. CWA keeps
its full s6 boot (cwa-init, ingest service, metadata detector, etc.).

## Building

Fly's own builders cannot build this image on the $1 trial account: the
Depot builder times out with a TLS handshake failure, and the legacy
remote builder needs a spare builder machine while the trial is already
at its 3-machine limit. So the image is built here, on GitHub Actions
(`.github/workflows/build.yml`), and pushed to
`ghcr.io/samhinz1/cwa-fly:latest` on every push to `main`.

## Deploying to Fly

```sh
flyctl deploy --image ghcr.io/samhinz1/cwa-fly:latest
```

Run from the directory containing `fly.toml`. The `--image` flag
overrides the `[build]` section, so no Fly builder machine is needed.
The app is `calibre-web-automated` (region `iad`, port 8083), with a
single 3 GB volume `cwa_config` mounted at `/config`.

First-run setup on the live app: point the Calibre library to
`/config/calibre-library` and the ingest folder to
`/config/cwa-book-ingest` — not the defaults, which live on ephemeral
disk and are lost on redeploy.
