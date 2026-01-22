# Use official Node.js 22 runtime as base image
FROM node:22-alpine

# Set working directory
WORKDIR /app

# Install dependencies
# Copy package files
COPY package.json ./
COPY package-lock.json* ./

# Install production dependencies
RUN npm install --only=production

# Copy application code
COPY . .

# Expose port for Firebase Functions emulator and HTTP
EXPOSE 3000 5001

# Set environment variables
ENV NODE_ENV=production
ENV PORT=3000

# Health check
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
    CMD node -e "require('http').get('http://localhost:3000', (r) => {if (r.statusCode !== 404) throw new Error(r.statusCode)})"

# Start the application
CMD ["npm", "start"]
