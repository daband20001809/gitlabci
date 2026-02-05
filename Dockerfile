# ==============================
# Build Stage
# ==============================
FROM node:20-alpine AS builder

# set working dir
WORKDIR /app

# copy package files
COPY package.json package-lock.json ./

# install dependencies
RUN npm ci

# copy entire monorepo (packages/*)
COPY . .

# build TS code (nếu repo dùng TS)
RUN npm run build

# ==============================
# Production Stage
# ==============================
FROM node:20-alpine AS production

WORKDIR /app

# only copy built files + package.json
COPY --from=builder /app/package.json ./
COPY --from=builder /app/node_modules ./node_modules
COPY --from=builder /app/packages/server/build ./build

# set environment
ENV NODE_ENV=production

# expose port used by server
EXPOSE 3000

# run app
CMD ["node", "build/main.js"]
