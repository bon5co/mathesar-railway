# mathesar-railway

[![Deploy on Railway](https://railway.com/button.svg)](https://railway.com/deploy/mathesar-or-just-updated-postgres-spread?referralCode=Z1xivh&utm_medium=integration&utm_source=template&utm_campaign=generic)

**Deploy on Railway:** [Mathesar template](https://railway.com/deploy/mathesar-or-just-updated-postgres-spread?referralCode=Z1xivh&utm_medium=integration&utm_source=template&utm_campaign=generic)

Railway wrapper image for [Mathesar](https://mathesar.org) — the open-source web UI for
your own PostgreSQL database (spreadsheet-style table editing, relationships, permissions).

Published image: `ghcr.io/bon5co/mathesar-railway:0.12`, a rolling tag. A scheduled build
(Mondays 03:00 UTC, and on every push to `main`) resolves the newest `0.12.z` Mathesar
release, passes it to the Dockerfile as `MATHESAR_VERSION`, and publishes the result as
`:0.12` and `:latest`. Mathesar is a 0.x project, where the minor version is the breaking
line, so the tag follows `0.12` and never crosses to `0.13` on its own.

## What this wrapper changes

1. **Closes the installation-claim window.** Upstream's `/complete_installation/` route is
   reachable by anyone until a superuser exists, and the account it creates is
   `is_superuser = True`. On a public Railway URL that means the first stranger to load the
   page owns the instance, and the deployer is locked out permanently (Mathesar's recovery
   path is an emailed reset link, and a fresh deploy has no SMTP). The entrypoint seeds the
   admin account *before* gunicorn binds the port, so the route is already closed when the
   first request arrives.
2. **Refuses to boot without an admin password**, rather than starting with the claim window
   open. It also fails fast on a missing database variable or `SECRET_KEY`.
3. **Re-applies the admin password on every boot**, which makes a redeploy a working password
   reset — the only recovery an SMTP-less deploy has.
4. **Persists uploaded data files** by pointing `MEDIA_ROOT` at `/data/media` on the Railway
   volume. Upstream defaults it to `BASE_DIR/.media/`, on the disposable container layer.
5. **Sizes Gunicorn from the container's cgroup** (`cpu.max`, then capped by `memory.max` at
   roughly 256 MiB per worker) instead of a fixed worker count.
6. **Does not pass `-f`** to `bin/mathesar`, so the in-container Postgres fallback can never
   silently mask a misconfigured external database.

## Environment

| Variable | Required | Notes |
| --- | --- | --- |
| `MATHESAR_ADMIN_USERNAME` | no | defaults to `admin` |
| `MATHESAR_ADMIN_PASSWORD` | yes | boot fails if empty |
| `SECRET_KEY` | yes | Django secret |
| `POSTGRES_HOST` and the database credential | yes | internal database |
| `POSTGRES_PORT` / `POSTGRES_USER` / `POSTGRES_DB` | no | default to `5432`, `postgres` and `postgres` in the image |
| `MEDIA_ROOT` | no | defaults to `/data/media` |
| `PORT` | no | injected by Railway |
