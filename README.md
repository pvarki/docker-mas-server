# docker-mas-server

Matrix Authentication Service (MAS) for the Deploy App integration stack.

Synapse delegates all authentication to MAS, and MAS in turn authenticates
users against the deployment's Keycloak over OIDC. Password login is disabled.

On startup the entrypoint renders `templates/config.yaml` with `envsubst`,
validates it with `mas-cli config check`, waits for Postgres and starts the
server.

## Environment variables

### Secrets

| Variable                  | Description                                                                                                            |
| ------------------------- | ---------------------------------------------------------------------------------------------------------------------- |
| `MAS_ENCRYPTION_SECRET`   | Encrypts cookies and MAS database fields. Must be hex-encoded (32 bytes). Must never change after first generation.    |
| `MAS_ADMIN_CLIENT_SECRET` | Secret for the admin API client; the same value goes to the caller of the MAS admin API (matrixrmapi)                  |
| `MAS_SYNAPSE_SECRET`      | Shared secret between Synapse and MAS for delegated authentication; the same value goes to Synapse's `homeserver.yaml` |

### Configuration

| Variable               | Description                                                                           |
| ---------------------- | ------------------------------------------------------------------------------------- |
| `MAS_PUBLIC_BASE`      | Public base URL of MAS                                                                |
| `MAS_WEB_BIND`         | Bind address of the public web listener (e.g. `[::]:8082`)                            |
| `MAS_SYNAPSE_ENDPOINT` | Internal URL of the Synapse homeserver                                                |
| `MAS_ADMIN_CLIENT_ID`  | ULID of the admin API client (fixed, not a secret)                                    |
| `SERVER_DOMAIN`        | Matrix homeserver name                                                                |
| `KC_ISSUER`            | Keycloak realm issuer URL                                                             |
| `KCDOMAIN`             | Keycloak hostname; the entrypoint points it at the Keycloak container in `/etc/hosts` |

### Database

| Variable            | Description              |
| ------------------- | ------------------------ |
| `POSTGRES_HOST`     | PostgreSQL hostname      |
| `POSTGRES_USER`     | PostgreSQL user          |
| `POSTGRES_DB`       | PostgreSQL database name |
| `POSTGRES_PASSWORD` | PostgreSQL password      |

An internal listener on port `8081` serves health, OAuth and the admin API.

## First-boot state (persisted in the `/data` volume)

- Keycloak OIDC client, registered by `kc_client_init` from the kraftwerk
  manifest at `/pvarki/kraftwerk-init.json`; credentials stored in
  `/data/oidc/registration.json`
- RSA-4096 token signing key (`/data/keys/`). Existing EC P-256 signing keys are retained in the configuration.

## Versioning

Versioning is handled with [bump-my-version](https://github.com/callowayproject/bump-my-version). To increment, use `bump-my-version bump <patch/minor/major>`.

You can use `bump-my-version show-bump` to see how each option would affect the version.
