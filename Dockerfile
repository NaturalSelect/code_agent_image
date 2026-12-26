FROM node:24-bookworm-slim AS base

RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates git \
    && rm -rf /var/lib/apt/lists/* \
    && install -d -o node -g node /workspace

ARG NPM_PACKAGE
RUN --mount=type=cache,target=/root/.npm \
    npm install --global --no-audit --no-fund "$NPM_PACKAGE"

USER node
WORKDIR /workspace

FROM base AS codex
RUN codex --version
ENTRYPOINT ["codex"]

FROM base AS claude-code
RUN claude --version
ENTRYPOINT ["claude"]
