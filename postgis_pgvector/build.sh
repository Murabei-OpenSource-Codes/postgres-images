#!/usr/bin/env bash
# Build Docker images: PostgreSQL + PostGIS (base) + pgvector (compiled in).
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DOCKERFILE="${SCRIPT_DIR}/Dockerfile"
VERSIONS_FILE="${SCRIPT_DIR}/versions"

IMAGE_NAME="${IMAGE_NAME:-postgis-pgvector}"
IMAGE_REGISTRY="${IMAGE_REGISTRY:-andrebaceti}"

PG_MAJOR="${PG_MAJOR:-15}"
POSTGIS_VERSION="${POSTGIS_VERSION:-3.5}"
PGVECTOR_VERSION="${PGVECTOR_VERSION:-v0.8.0}"

DOCKER_BUILD_EXTRA=()
PUSH_IMAGES=0

usage() {
    cat <<'EOF'
Build PostgreSQL images with PostGIS and pgvector.

Usage:
  ./build.sh                     Build one image (env or defaults below)
  ./build.sh matrix              Build every row in ./versions
  ./build.sh push                Push tags from ./versions (no rebuild)
  ./build.sh matrix --push       Build matrix and push to registry
  ./build.sh --help

Docker Hub (default registry murabeids):
  docker login
  ./build.sh push
  # or: ./build.sh matrix --push

Environment (single build):
  PG_MAJOR           PostgreSQL major (default: 15)
  POSTGIS_VERSION    PostGIS minor for postgis/postgis tag (default: 3.5)
  PGVECTOR_VERSION   pgvector git tag (default: v0.8.0)
  IMAGE_NAME         Repository name (default: postgis-pgvector)
  IMAGE_REGISTRY     Docker Hub user/org (default: murabeids)

Options:
  --push             Push each image after build (with matrix or single)
  --no-cache         Pass --no-cache to docker build

Image tag format:
  [registry/]name:PG_MAJOR-POSTGIS-PGVECTOR
  Example: murabeids/postgis-pgvector:15-3.5-v0.8.0

Base image: postgis/postgis:PG_MAJOR-POSTGIS_VERSION
EOF
}

image_ref() {
    local tag="$1"
    if [[ -n "${IMAGE_REGISTRY}" ]]; then
        echo "${IMAGE_REGISTRY%/}/${IMAGE_NAME}:${tag}"
    else
        echo "${IMAGE_NAME}:${tag}"
    fi
}

build_one() {
    local pg_major="$1"
    local postgis_version="$2"
    local pgvector_version="$3"
    local tag="${pg_major}-${postgis_version}-${pgvector_version}"
    local ref
    ref="$(image_ref "${tag}")"

    echo "Building ${ref} (base postgis/postgis:${pg_major}-${postgis_version})"
    docker build "${DOCKER_BUILD_EXTRA[@]}" \
        --build-arg "PG_MAJOR=${pg_major}" \
        --build-arg "POSTGIS_VERSION=${postgis_version}" \
        --build-arg "PGVECTOR_VERSION=${pgvector_version}" \
        -t "${ref}" \
        -f "${DOCKERFILE}" \
        "${SCRIPT_DIR}"

    if [[ "${PUSH_IMAGES}" -eq 1 ]]; then
        push_one "${pg_major}" "${postgis_version}" "${pgvector_version}"
    fi
}

push_one() {
    local pg_major="$1"
    local postgis_version="$2"
    local pgvector_version="$3"
    local tag="${pg_major}-${postgis_version}-${pgvector_version}"
    local ref
    ref="$(image_ref "${tag}")"
    echo "Pushing ${ref}"
    docker push "${ref}"
}

push_matrix() {
    if [[ ! -f "${VERSIONS_FILE}" ]]; then
        echo "Missing versions file: ${VERSIONS_FILE}" >&2
        exit 1
    fi
    while IFS= read -r line || [[ -n "${line}" ]]; do
        line="${line%%#*}"
        line="$(echo "${line}" | xargs)"
        [[ -z "${line}" ]] && continue
        read -r pg postgis pgvector <<< "${line}"
        push_one "${pg}" "${postgis}" "${pgvector}"
    done < "${VERSIONS_FILE}"
}

build_matrix() {
    if [[ ! -f "${VERSIONS_FILE}" ]]; then
        echo "Missing versions file: ${VERSIONS_FILE}" >&2
        exit 1
    fi
    while IFS= read -r line || [[ -n "${line}" ]]; do
        line="${line%%#*}"
        line="$(echo "${line}" | xargs)"
        [[ -z "${line}" ]] && continue
        read -r pg postgis pgvector <<< "${line}"
        build_one "${pg}" "${postgis}" "${pgvector}"
    done < "${VERSIONS_FILE}"
}

parse_args() {
    local mode="single"
    while [[ $# -gt 0 ]]; do
        case "$1" in
            matrix)
                mode="matrix"
                shift
                ;;
            push)
                mode="push"
                shift
                ;;
            --push)
                PUSH_IMAGES=1
                shift
                ;;
            --no-cache)
                DOCKER_BUILD_EXTRA+=(--no-cache)
                shift
                ;;
            -h|--help)
                usage
                exit 0
                ;;
            *)
                echo "Unknown argument: $1" >&2
                usage >&2
                exit 1
                ;;
        esac
    done
    if [[ "${mode}" == "matrix" ]]; then
        build_matrix
    elif [[ "${mode}" == "push" ]]; then
        push_matrix
    else
        build_one "${PG_MAJOR}" "${POSTGIS_VERSION}" "${PGVECTOR_VERSION}"
    fi
}

parse_args "$@"
