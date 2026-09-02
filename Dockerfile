# This dockerfile defines a minimal, stable base image
# .devcontainer.json can be used to bring in additional dev tooling on top as "Features"
ARG UV_VERSION=0.12.8
FROM ghcr.io/astral-sh/uv:${UV_VERSION} AS uv

ARG PNPM_VERSION=11.25.0
FROM node:22-trixie
COPY --from=uv /uv /uvx /bin/

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
    git \
    openssh-client \
    postgresql \
    postgresql-client \
    && rm -rf /var/lib/apt/lists/*

RUN npm install --global "pnpm@${PNPM_VERSION}" \
    && pnpm --version

RUN mkdir -p /workspace \
    && chown node:node /workspace

COPY --chmod=0755 scripts/bootstrap /usr/local/bin/gc-workspace-bootstrap
COPY --chmod=0755 scripts/seed-testdb /usr/local/bin/gc-workspace-seed-testdb
COPY workspace-root/ /usr/local/share/gc-workspace/workspace-root/

ENV LANG=C.UTF-8

WORKDIR /workspace
USER node

CMD ["sleep", "infinity"]
