# Stage 1: Build Flutter web application
FROM debian:bookworm as builder

# Install dependencies
RUN apt-get update && apt-get install -y \
    git \
    curl \
    unzip \
    wget \
    && rm -rf /var/lib/apt/lists/*

# Install Flutter
RUN git clone https://github.com/flutter/flutter.git /flutter && \
    cd /flutter && \
    git checkout stable

ENV PATH="/flutter/bin:${PATH}"

# Run flutter doctor to accept licenses
RUN flutter doctor --android-licenses -y 2>/dev/null || true && \
    flutter config --enable-web && \
    flutter pub global activate webdev

# Set working directory
WORKDIR /app

# Copy pubspec files
COPY pubspec.yaml pubspec.lock* ./

# Get Flutter dependencies
RUN flutter pub get || true

# Copy application code
COPY . .

# Build web application (suppress warnings)
RUN flutter build web --release --no-tree-shake-icons 2>&1 | grep -v "Warning" || true

# Stage 2: Serve the web application
FROM nginx:alpine

# Remove default nginx config
RUN rm -f /etc/nginx/conf.d/default.conf

# Copy custom nginx config
COPY nginx.conf /etc/nginx/conf.d/default.conf

# Copy built web app from builder stage
COPY --from=builder /app/build/web /usr/share/nginx/html

# Expose port 80
EXPOSE 80

# Health check
HEALTHCHECK --interval=30s --timeout=3s --start-period=10s --retries=3 \
    CMD wget --quiet --tries=1 --spider http://localhost/ || exit 1

# Start nginx
CMD ["nginx", "-g", "daemon off;"]
