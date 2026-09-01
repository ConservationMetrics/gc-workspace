ARG NODE_VERSION=22.13.1
ARG DEBIAN_VERSION=bookworm-slim

FROM node:${NODE_VERSION}-${DEBIAN_VERSION}

ARG USERNAME=dev
ARG USER_UID=1001
ARG USER_GID=1001
ARG PNPM_VERSION=10.15.0

# Playwright browser runtime libraries cover Chromium for the non-root user;
# browsers themselves install per-user via `playwright install chromium`.
RUN apt-get update \
    && apt-get install -y --no-install-recommends \
    build-essential \
    ca-certificates \
    curl \
    git \
    inotify-tools \
    libasound2 \
    libatk-bridge2.0-0 \
    libatk1.0-0 \
    libatspi2.0-0 \
    libcairo2 \
    libcups2 \
    libdbus-1-3 \
    libdrm2 \
    libgbm1 \
    libglib2.0-0 \
    libnspr4 \
    libnss3 \
    libpango-1.0-0 \
    libx11-6 \
    libx11-xcb1 \
    libxcb1 \
    libxcomposite1 \
    libxdamage1 \
    libxext6 \
    libxfixes3 \
    libxkbcommon0 \
    libxrandr2 \
    openssh-client \
    pipx \
    postgresql-client \
    python3 \
    python3-pip \
    python3-venv \
    ripgrep \
    && rm -rf /var/lib/apt/lists/*

# Python tooling used by gc-scripts-hub. Bookworm enforces PEP 668, so
# --break-system-packages is required for a system-wide install.
RUN python3 -m pip install --break-system-packages tox uv

# Install pnpm directly rather than leaving Corepack's runtime shim in place.
# A repository without `packageManager` makes Corepack download its current
# default pnpm release, which is nondeterministic and may not support this Node version.
RUN corepack disable \
    && npm install --global "pnpm@${PNPM_VERSION}" opencode-ai@latest \
    && pnpm --version \
    && opencode --version

RUN groupadd --gid "$USER_GID" "$USERNAME" \
    && useradd --uid "$USER_UID" --gid "$USER_GID" --create-home --shell /bin/bash "$USERNAME" \
    && mkdir -p \
      /workspace \
      "/home/$USERNAME/.cache" \
      "/home/$USERNAME/.config/opencode" \
      "/home/$USERNAME/.local/bin" \
      "/home/$USERNAME/.local/share/opencode" \
    && chown -R "$USERNAME:$USERNAME" /workspace "/home/$USERNAME"

COPY --chmod=0755 scripts/bootstrap /usr/local/bin/gc-workspace-bootstrap
COPY --chmod=0755 scripts/seed-testdb /usr/local/bin/gc-workspace-seed-testdb
COPY workspace-root/ /usr/local/share/gc-workspace/workspace-root/

ENV LANG=C.UTF-8
# `/home/dev` persists between image rebuilds. Keep image-owned tools first so
# a stale user-local package-manager shim cannot override the pinned versions.
ENV PATH="/usr/local/bin:/home/dev/.local/bin:${PATH}"

WORKDIR /workspace
USER dev

CMD ["sleep", "infinity"]
