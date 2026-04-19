ARG NODE_VERSION=24.13.0-slim
ARG NGINXINC_IMAGE_TAG=alpine3.22

# Stage 1: dependencies
FROM node:${NODE_VERSION} AS dependencies
WORKDIR /app

COPY package.json pnpm-lock.yaml ./
RUN npm install -g pnpm && pnpm install

# Stage 2: build
FROM node:${NODE_VERSION} AS builder
WORKDIR /app

# Copy node_modules FIRST
COPY --from=dependencies /app/node_modules ./node_modules

# Copy everything EXCEPT node_modules (important)
COPY . .

# Build
RUN npx next build

# Stage 3: nginx
FROM nginxinc/nginx-unprivileged:${NGINXINC_IMAGE_TAG}

COPY nginx.conf /etc/nginx/nginx.conf
COPY --from=builder /app/out /usr/share/nginx/html

EXPOSE 8080