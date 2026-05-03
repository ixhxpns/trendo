FROM node:20-alpine AS deps-prod

ENV HUSKY=0

RUN apk add --no-cache python3 make g++ vips-dev

WORKDIR /app
COPY package.json yarn.lock ./
RUN yarn install --production --frozen-lockfile

FROM node:20-alpine AS builder

ENV HUSKY=0

RUN apk add --no-cache python3 make g++ vips-dev

WORKDIR /app
COPY package.json yarn.lock ./
RUN yarn install --frozen-lockfile

COPY . .
RUN yarn build

FROM node:20-alpine AS runner

ENV HUSKY=0 \
    NODE_ENV=production

RUN apk add --no-cache vips

WORKDIR /app

COPY package.json yarn.lock ./
COPY --from=deps-prod /app/node_modules ./node_modules
COPY --from=builder /app/dist ./dist
COPY templates/ ./templates/
COPY src/certs/ ./dist/certs/

EXPOSE 3000

CMD ["yarn", "start:prod"]
