FROM node:20-alpine

WORKDIR /app

COPY package.json yarn.lock ./
RUN yarn install --production

COPY . /app

EXPOSE 3000

CMD [ "yarn", "start:prod" ]
