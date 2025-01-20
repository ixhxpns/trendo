    FROM node:20-alpine3.18 AS builder

    WORKDIR /app
    
    COPY package.json yarn.lock ./
    RUN yarn install
    
    COPY . .
    
    RUN yarn build
    
    

    FROM node:20-alpine3.18
    
    WORKDIR /app
    
    
    COPY --from=builder /app/dist ./dist
    COPY --from=builder /app/node_modules ./node_modules
    COPY package.json yarn.lock ./
    
    EXPOSE 3000
    
    CMD ["node", "dist/main.js"]
    