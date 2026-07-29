# Build args must match postgis/postgis tag: ${PG_MAJOR}-${POSTGIS_VERSION}
ARG PG_MAJOR=15
ARG POSTGIS_VERSION=3.5
# PostgreSQL 18 requires pgvector >= v0.8.1; see versions matrix.
ARG PGVECTOR_VERSION=v0.8.0

FROM postgis/postgis:${PG_MAJOR}-${POSTGIS_VERSION}

ARG PG_MAJOR
ARG PGVECTOR_VERSION

# Compile pgvector against the PostgreSQL major in the base image.
RUN apt-get update && apt-get install -y --no-install-recommends \
        build-essential \
        ca-certificates \
        git \
        postgresql-server-dev-${PG_MAJOR} \
    && git clone --branch "${PGVECTOR_VERSION}" --depth 1 \
        https://github.com/pgvector/pgvector.git /tmp/pgvector \
    && cd /tmp/pgvector \
    && make \
    && make install \
    && rm -rf /tmp/pgvector \
    && apt-get purge -y --auto-remove \
        build-essential \
        git \
        postgresql-server-dev-${PG_MAJOR} \
    && rm -rf /var/lib/apt/lists/*
