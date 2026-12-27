FROM node:24-bookworm-slim AS base

RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates git \
    && rm -rf /var/lib/apt/lists/* \
    && install -d -o node -g node /workspace

WORKDIR /workspace

FROM base AS antigravity-download
ARG AGY_URL
ARG AGY_SHA512
ADD ${AGY_URL} agy.tar.gz
RUN echo "${AGY_SHA512}  agy.tar.gz" | sha512sum -c - \
    && tar -xzf agy.tar.gz antigravity

FROM base AS antigravity-cli
COPY --from=antigravity-download --chmod=0755 /workspace/antigravity /usr/local/bin/agy
ENV AGY_CLI_DISABLE_AUTO_UPDATE=true
USER node
RUN agy --version
ENTRYPOINT ["agy"]

FROM base AS npm-cli
ARG NPM_PACKAGE
RUN --mount=type=cache,target=/root/.npm \
    npm install --global --no-audit --no-fund "$NPM_PACKAGE"

USER node

FROM npm-cli AS codex
RUN codex --version
ENTRYPOINT ["codex"]

FROM npm-cli AS claude-code
RUN claude --version
ENTRYPOINT ["claude"]
