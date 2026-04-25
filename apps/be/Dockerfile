FROM node:20-alpine

WORKDIR /app

COPY package.json yarn.lock ./
RUN yarn install --production

COPY .env .env

COPY . .
COPY templates/ ./templates/
COPY src/certs/ dist/certs/

EXPOSE 3000

CMD [ "yarn", "start:prod" ]