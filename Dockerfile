FROM node:18-alpine3.18

WORKDIR /app

COPY package.json yarn.lock ./
RUN yarn install --production

COPY . /app

EXPOSE 3000

CMD [ "yarn", "start:prod" ]
