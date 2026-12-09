# Mathesar — Railway wrapper image.
#
# Upstream ships no authentication bootstrap: /complete_installation/ is an
# unauthenticated form that creates the first superuser, so on a public URL the
# first stranger to load the page owns the instance and the deployer is locked
# out permanently (password recovery is an emailed link, and a fresh deploy has
# no SMTP). This wrapper seeds the admin account before the HTTP port is bound,
# re-applies the credential on every boot so a redeploy is a working password
# reset, refuses to start without a password, keeps uploaded data files on the
# volume, and sizes Gunicorn from the container's own cgroup limits.
# upstream: mathesar-foundation/mathesar
# Mathesar is a 0.x project and publishes no rolling tag, only exact releases and
# `latest`. For a 0.x project the minor is the breaking line, so the scheduled
# build resolves the newest 0.12.z release and passes it here; this default is
# only what a bare `docker build` uses. The published tag is `:0.12`.
ARG MATHESAR_VERSION=0.12.0
FROM mathesar/mathesar:${MATHESAR_VERSION}

COPY railway-seed-admin.py /railway/seed-admin.py
COPY railway-entrypoint.sh /railway/entrypoint.sh
RUN chmod +x /railway/entrypoint.sh

# Values that are the same on every deployment live in the image, not in the
# template: Railway publishes a plain-value template variable as a required
# blank, which would leave the internal database user, name and port empty and
# make the entrypoint refuse to start. A service variable of the same name
# still overrides these.
ENV MEDIA_ROOT=/data/media \
    MATHESAR_ADMIN_USERNAME=admin \
    POSTGRES_PORT=5432 \
    POSTGRES_USER=postgres \
    POSTGRES_DB=postgres

ENTRYPOINT ["/railway/entrypoint.sh"]
