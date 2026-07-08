FROM ghcr.io/element-hq/matrix-authentication-service:1.18.0 AS mas-dist

# Base MUST track the Debian release the upstream image is built on (trixie):
# mas-cli is a dynamically linked glibc binary.
FROM debian:trixie-slim AS osdeps
RUN apt-get update \
    && apt-get install -y \
        ca-certificates \
        curl \
        gettext \
        jq \
        openssl \
        tini \
    && rm -rf /var/lib/apt/lists/* \
    && curl https://raw.githubusercontent.com/vishnubob/wait-for-it/master/wait-for-it.sh -o /usr/bin/wait-for-it.sh \
    && chmod a+x /usr/bin/wait-for-it.sh
COPY --from=mas-dist /usr/local/bin/mas-cli /usr/local/bin/mas-cli
COPY --from=mas-dist /usr/local/share/mas-cli /usr/local/share/mas-cli
COPY --from=ghcr.io/pvarki/keycloak-helper-tool:1.1.2-260630 /kc_client_init /kc_client_init

FROM osdeps AS run
WORKDIR /opt/mas
COPY scripts/mas-entrypoint.sh ./scripts/mas-entrypoint.sh
COPY templates/config.yaml ./templates/config.yaml
RUN chmod +x /opt/mas/scripts/mas-entrypoint.sh
ENTRYPOINT ["/usr/bin/tini", "--", "/opt/mas/scripts/mas-entrypoint.sh"]
