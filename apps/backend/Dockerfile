FROM node:20-alpine AS builder

ENV HUSKY=0

WORKDIR /app

COPY package.json yarn.lock ./
RUN yarn install --frozen-lockfile

COPY . .
RUN yarn build

FROM node:20-alpine AS runner

ENV HUSKY=0 \
    NODE_ENV=production

WORKDIR /app

COPY package.json yarn.lock ./
RUN yarn install --production --frozen-lockfile

COPY --from=builder /app/dist ./dist
COPY templates/ ./templates/
COPY src/certs/ ./dist/certs/

EXPOSE 3000

CMD ["yarn", "start:prod"]
