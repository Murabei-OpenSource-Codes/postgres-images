# Changelog

All notable changes to images in this repository are documented here.

The format is based on [Keep a Changelog](https://keepachangelog.com/), and
this project uses Semantic Versioning for **repository releases**. Docker Hub
tags for `postgis-pgvector` encode
`PG_MAJOR-POSTGIS_VERSION-PGVECTOR_VERSION` (not the repository version alone).

## [1.0.0] - 2026-07-29

Initial publish of the PostGIS + pgvector image family on Docker Hub
(`murabeids/postgis-pgvector`).

### Added

- `postgis_pgvector/Dockerfile` — extends `postgis/postgis` with pgvector
  built from a pinned git tag
- `postgis_pgvector/build.sh` — single build, version matrix, and push to
  Docker Hub
- `postgis_pgvector/versions` — build matrix for PostgreSQL 15–18
- Docker tags:
  - `15-3.5-v0.8.0`
  - `16-3.5-v0.8.0`
  - `17-3.5-v0.8.0`
  - `18-3.6-v0.8.2` (pgvector v0.8.2 required for PostgreSQL 18)
