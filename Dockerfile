# This Dockerfile defines the stable workspace image and development tools.
ARG UV_VERSION=0.12.8
FROM ghcr.io/astral-sh/uv:${UV_VERSION} AS uv

ARG PNPM_VERSION=11.25.0
FROM node:22-trixie
COPY --from=uv /uv /uvx /bin/

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
    curl \
    git \
    openssh-client \
    postgresql \
    postgresql-client \
    && rm -rf /var/lib/apt/lists/*

RUN npm install --global "pnpm@${PNPM_VERSION}" \
    && pnpm --version

RUN curl -fsSL https://opencode.ai/install | bash \
    && install -m 0755 "$HOME/.opencode/bin/opencode" /usr/local/bin/opencode \
    && rm -rf "$HOME/.opencode"

# Retain the Node image's uid/gid (normally 1000) so persisted volumes remain writable.
RUN usermod --login developer --home /home/developer --move-home node \
    && groupmod --new-name developer node

# Keep global npm installs available to the non-root development user.
ENV NPM_CONFIG_PREFIX=/home/developer/.npm-global
ENV PATH=/home/developer/.npm-global/bin:${PATH}

RUN mkdir -p /home/developer/.npm-global /workspace \
    && chown -R developer:developer /home/developer/.npm-global /workspace

COPY --chmod=0755 scripts/bootstrap /usr/local/bin/gc-workspace-bootstrap
COPY --chmod=0755 scripts/seed-dev-warehouse /usr/local/bin/gc-workspace-seed-dev-warehouse
COPY --chmod=0755 scripts/seed-testdb /usr/local/bin/gc-workspace-seed-testdb
COPY workspace-root/ /usr/local/share/gc-workspace/workspace-root/

ENV LANG=C.UTF-8

WORKDIR /workspace
USER developer

CMD ["sleep", "infinity"]
