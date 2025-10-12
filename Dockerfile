firebase init hosting:github# 1. Base Image: Use the official Node.js 20 slim image for better compatibility
FROM node:20-bookworm-slim AS base

# 2. Set working directory
WORKDIR /app

# 3. Install dependencies
# Copy package.json and lock file
COPY package*.json ./
# Install production dependencies
RUN npm ci --only=production

# 4. Build the application
# Copy the rest of the application code
COPY . .
# Set NODE_ENV to production for the build
ENV NODE_ENV=production
# Run the Next.js build
RUN npm run build

# 5. Production Image: Create a smaller final image
FROM node:20-bookworm-slim AS production

WORKDIR /app

# Set NODE_ENV to production for running the app
ENV NODE_ENV=production

# Copy built assets from the build stage
COPY --from=base /app/public ./public
COPY --from=base /app/.next/standalone ./
COPY --from=base /app/.next/static ./.next/static

# 6. Start the server
# Expose the port the app runs on
EXPOSE 3000
# The command to start the app
CMD ["node", "server.js"]
