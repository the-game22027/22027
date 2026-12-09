# Multi-stage production/cloud image for @the-game/backend (Node 24 LTS).
# Runs API + Worker in one process (`start-cloud.mts`) so it fits inside a 512 MB free-tier container.
# For multi-process production, override CMD with `["node", "dist/main.api.js"]` or `["node", "dist/main.worker.js"]`.

FROM node:24-slim AS builder
WORKDIR /app

COPY package.json package-lock.json prisma.config.ts ./
COPY prisma ./prisma
RUN npm ci

COPY tsconfig*.json nest-cli*.json ./
COPY src ./src
COPY config ./config
# Allow TypeScript compilation to spill into swap on 1 GB RAM VMs (Node defaults V8 heap to 50% of physical RAM).
RUN NODE_OPTIONS="--max-old-space-size=1536" npm run build

# Strip devDependencies while preserving compiled native addons (argon2, sharp),
# then reinstall only the pinned Prisma CLI (with its schema-engine binary baked into the image)
# so `prisma migrate deploy` runs offline in ~2 seconds at container boot.
RUN PRISMA_VERSION="$(node -p "require('./package.json').devDependencies.prisma")" \
 && npm prune --omit=dev \
 && npm install --no-save --no-audit --no-fund "prisma@${PRISMA_VERSION}"

FROM node:24-slim AS runtime
WORKDIR /app

# Needed by Prisma's schema engine for TLS verification and clean shutdowns.
RUN apt-get update \
 && apt-get install -y --no-install-recommends ca-certificates openssl \
 && rm -rf /var/lib/apt/lists/*

COPY --from=builder /app/package.json ./package.json
COPY --from=builder /app/prisma.config.ts ./prisma.config.ts
COPY --from=builder /app/node_modules ./node_modules
COPY --from=builder /app/dist ./dist
COPY --from=builder /app/prisma ./prisma
COPY --from=builder /app/config ./config
COPY scripts/start-cloud.mts ./scripts/start-cloud.mts

RUN mkdir -p /app/var/media && chown -R node:node /app
USER node

ENV PORT=10000
EXPOSE 10000

CMD ["node", "scripts/start-cloud.mts"]
