FROM docker:cli AS docker-cli
FROM oven/bun:1.4.2 AS bun
FROM node:24.22.1-trixie-slim
ARG CODEX_CLI_VERSION=0.171.0
COPY --from=bun /usr/local/bin/bun /usr/local/bin/bun
ENV BUN_INSTALL=/opt/bun
ENV PATH="/opt/bun/bin:${PATH}"
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates git ripgrep tini \
    && bun install --global "@openai/codex@${CODEX_CLI_VERSION}" \
    && rm -rf /usr/local/lib/node_modules/npm /usr/local/bin/npm /usr/local/bin/npx \
    && mkdir -p /workspace /state/auth && chown -R node:node /workspace /state \
    && apt-get clean
COPY --from=docker-cli /usr/local/bin/docker /usr/local/bin/docker
WORKDIR /opt/codex-mcp
COPY package.json bun.lock ./
RUN bun install --frozen-lockfile --production
COPY src ./src
USER node
ENV HOST=0.0.0.0 PORT=8879 CODEX_MCP_WORKSPACE=/workspace CODEX_MCP_JOB_DIR=/state/jobs CODEX_MCP_AUTH_HOME=/state/auth CODEX_HOME=/state/auth CODEX_MCP_IMAGES_DIR=/state/images
EXPOSE 8879
ENTRYPOINT ["tini", "--", "node", "src/main.mjs"]
CMD ["--transport", "http"]
