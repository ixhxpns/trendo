FROM node:20-slim AS deps-prod

ENV HUSKY=0

RUN apt-get update && apt-get install -y --no-install-recommends \
      python3 \
      build-essential \
      libvips-dev \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app
COPY package.json yarn.lock ./
RUN yarn install --production --frozen-lockfile

FROM node:20-slim AS builder

ENV HUSKY=0

RUN apt-get update && apt-get install -y --no-install-recommends \
      python3 \
      build-essential \
      libvips-dev \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app
COPY package.json yarn.lock ./
RUN yarn install --frozen-lockfile

COPY . .
RUN yarn build

FROM node:20-slim AS runner

ENV HUSKY=0 \
    NODE_ENV=production

RUN apt-get update && apt-get install -y --no-install-recommends \
      libvips42 \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

COPY package.json yarn.lock ./
COPY --from=deps-prod /app/node_modules ./node_modules
COPY --from=builder /app/dist ./dist
COPY templates/ ./templates/
COPY src/certs/ ./dist/certs/

EXPOSE 3000

CMD ["yarn", "start:prod"]
