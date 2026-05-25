# --- Build stage ---
FROM node:20-slim AS build

WORKDIR /app

# Copy package files and install ALL dependencies (including devDependencies for build)
COPY package*.json ./
RUN npm ci --ignore-scripts

# Copy source files needed for build
COPY src ./src
COPY scripts ./scripts
COPY tsconfig.json ./

# Build the TypeScript source into dist/
RUN npm run build

# --- Production stage ---
FROM node:20-slim

WORKDIR /app

# Copy package files and install production dependencies only
COPY package*.json ./
RUN npm ci --only=production --ignore-scripts

# Copy built distribution files from build stage
COPY --from=build /app/dist ./dist

# Create directory for config files
RUN mkdir -p /config

# Set environment variables
ENV NODE_ENV=production
ENV GOOGLE_DRIVE_OAUTH_CREDENTIALS=/config/gcp-oauth.keys.json
ENV GOOGLE_DRIVE_MCP_TOKEN_PATH=/config/tokens.json

# Make the main script executable
RUN chmod +x dist/index.js

# Run as non-root user
USER node

# Start the server
ENTRYPOINT ["node", "dist/index.js"]
