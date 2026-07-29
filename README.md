# postgres-images

Docker images for PostgreSQL with optional extensions, maintained for Murabei
deployments.

## Objective and motivation

This repository builds and publishes container images that extend official
PostGIS images with the **pgvector** extension compiled for each PostgreSQL
major version.

### Why this exists

The `postgis/postgis` images ship PostGIS but not pgvector. Murabei services
that need geospatial and vector search require a single image with both
extensions, with pinned PostgreSQL, PostGIS, and pgvector versions.

### How it is used

Operators or CI run `postgis_pgvector/build.sh` to build images and push them
to Docker Hub (`murabeids/postgis-pgvector`). Application and platform teams
pull a tag that matches their PostgreSQL major and extension pins.

### Scope

- In scope: Docker build scripts, version matrix, and published image tags.
- Out of scope: database migrations, Helm charts, and application configuration
  (handled in deploy repositories).

## Images

| Directory | Image | Registry (default) |
|-----------|-------|--------------------|
| `postgis_pgvector/` | `postgis-pgvector` | `murabeids/postgis-pgvector` |

Each published tag encodes versions:

```text
PG_MAJOR-POSTGIS_VERSION-PGVECTOR_VERSION
```

Example: `murabeids/postgis-pgvector:15-3.5-v0.8.0`.

Current matrix: see `postgis_pgvector/versions`.

## Prerequisites

- Docker Engine with build and push access
- Network access to Docker Hub and GitHub (pgvector source clone during build)
- Docker Hub account with push rights to the `murabeids` namespace

## Quick start

Build one image (defaults: PostgreSQL 15, PostGIS 3.5, pgvector v0.8.0):

```bash
cd postgis_pgvector
./build.sh
```

Build every row in the version matrix:

```bash
cd postgis_pgvector
./build.sh matrix
```

Log in and push all matrix tags to Docker Hub:

```bash
docker login
cd postgis_pgvector
./build.sh push
```

Build the matrix and push in one step:

```bash
cd postgis_pgvector
./build.sh matrix --push
```

Run a container (PostgreSQL 15 example; adjust tag and volume path):

```bash
docker run --rm -e POSTGRES_PASSWORD=example \
  -v pgdata:/var/lib/postgresql/data \
  murabeids/postgis-pgvector:15-3.5-v0.8.0
```

After the database starts, enable extensions:

```sql
CREATE EXTENSION IF NOT EXISTS postgis;
CREATE EXTENSION IF NOT EXISTS vector;
```

## Configuration

Environment variables for `postgis_pgvector/build.sh`:

| Variable | Default | Purpose |
|----------|---------|---------|
| `PG_MAJOR` | `15` | PostgreSQL major (single build) |
| `POSTGIS_VERSION` | `3.5` | PostGIS line for base `postgis/postgis` tag |
| `PGVECTOR_VERSION` | `v0.8.0` | pgvector git tag to compile |
| `IMAGE_NAME` | `postgis-pgvector` | Docker image repository name |
| `IMAGE_REGISTRY` | `murabeids` | Docker Hub user or organization |

Edit `postgis_pgvector/versions` to add or change matrix rows. The base image
must exist on Docker Hub as `postgis/postgis:PG_MAJOR-POSTGIS_VERSION`.

### PostgreSQL 18 data directory

For tags with PostgreSQL **18**, mount the data volume at
`/var/lib/postgresql`, not `/var/lib/postgresql/data`. Tags for PostgreSQL
**14–17** use `/var/lib/postgresql/data`. See PostGIS image documentation.

### pgvector on PostgreSQL 18

PostgreSQL 18 requires **pgvector v0.8.1 or newer** (API change in
`vacuum_delay_point`). The matrix uses **v0.8.2** for PG 18; see
`postgis_pgvector/versions`.

## Changelog

Release notes: [CHANGELOG.md](CHANGELOG.md).

## License

See repository license file when present.
