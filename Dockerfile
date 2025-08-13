# syntax=docker/dockerfile:1

# --- Dependencies stage ---
FROM node:20-alpine AS deps
WORKDIR /app
COPY package*.json ./
RUN npm ci --omit=dev

# --- Runner stage ---
FROM node:20-alpine AS runner
WORKDIR /app

# Copy production node_modules from deps
COPY --from=deps /app/node_modules ./node_modules

# Copy all source files
COPY . .

# Use non-root user
USER node

ENV NODE_ENV=production
ENV PORT=3000
ENV BASE_URL=http://localhost:3000

EXPOSE 3000

HEALTHCHECK --interval=30s --timeout=5s --start-period=5s --retries=3 \
  CMD curl -f http://localhost:${PORT}/healthz || exit 1

CMD ["node", "src/index.js"]
