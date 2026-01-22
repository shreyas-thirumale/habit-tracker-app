# Docker Containerization Guide - Habit Tracker App

## Overview
This guide provides step-by-step instructions for containerizing and deploying the Habit Tracker application using Docker.

## Project Structure
```
├── backend/functions/          # Node.js Firebase Cloud Functions
│   ├── Dockerfile
│   └── .dockerignore
├── frontend/                   # Flutter Web Application
│   ├── Dockerfile
│   ├── nginx.conf
│   └── .dockerignore
├── docker-compose.yml          # Local development setup
└── .env.example               # Environment variables template
```

## Prerequisites
- Docker Desktop (v28.0.4 or later) - Already installed ✓
- Docker daemon running
- GitHub credentials (for pulling private repositories if needed)
- Firebase project credentials
- OpenAI API key (for AI Coach feature)

## Step 1: Prepare Environment Variables

### 1.1 Create .env file from template
```bash
# Copy the example environment file
copy .env.example .env

# Or on Linux/Mac:
# cp .env.example .env
```

### 1.2 Fill in your credentials
Edit `.env` and add your actual values:

**For Backend:**
- `FIREBASE_PROJECT_ID` - Get from Firebase Console
- `FIREBASE_PRIVATE_KEY` - From service account JSON
- `FIREBASE_CLIENT_EMAIL` - From service account JSON
- `OPENAI_API_KEY` - From OpenAI platform

**For Frontend:**
- `FIREBASE_WEB_API_KEY` - From Firebase Console > Project Settings
- `FIREBASE_AUTH_DOMAIN` - Your Firebase domain
- `FIREBASE_PROJECT_ID` - Same as backend
- `FIREBASE_STORAGE_BUCKET` - Your storage bucket
- `FIREBASE_MESSAGING_SENDER_ID` - From Firebase Console
- `FIREBASE_APP_ID` - From Firebase Console

## Step 2: Build Docker Images

### Option A: Build Individual Services

**Build Backend:**
```bash
cd backend/functions
docker build -t habit-tracker-backend:1.0.0 .
cd ../..
```

**Build Frontend:**
```bash
cd frontend
docker build -t habit-tracker-frontend:1.0.0 .
cd ..
```

### Option B: Build Using Docker Compose (Recommended)
```bash
docker-compose build
```

## Step 3: Run Containers

### Option A: Run Individual Services
```bash
# Run Backend
docker run -d --name habit-tracker-backend \
  -p 3000:3000 \
  -p 5001:5001 \
  --env-file .env \
  habit-tracker-backend:1.0.0

# Run Frontend
docker run -d --name habit-tracker-frontend \
  -p 80:80 \
  --env-file .env \
  --link habit-tracker-backend:backend \
  habit-tracker-frontend:1.0.0
```

### Option B: Run Using Docker Compose (Recommended)
```bash
docker-compose up -d
```

To view logs:
```bash
docker-compose logs -f
```

## Step 4: Verify Containers Are Running

```bash
# Check container status
docker-compose ps

# Or list all containers:
docker ps
```

Expected output:
```
CONTAINER ID    IMAGE                              STATUS              PORTS
xxx             habit-tracker-backend:1.0.0        Up 2 minutes        0.0.0.0:3000->3000/tcp
yyy             habit-tracker-frontend:1.0.0       Up 1 minute         0.0.0.0:80->80/tcp
```

## Step 5: Test the Application

### Backend Health Check
```bash
curl http://localhost:3000/
```

### Frontend Access
```bash
# Open browser and navigate to:
http://localhost
```

### View Container Logs
```bash
# Backend logs
docker logs habit-tracker-backend

# Frontend logs
docker logs habit-tracker-frontend

# All logs
docker-compose logs -f
```

## Container Details

### Backend Container (Node.js Firebase Functions)
- **Image**: `habit-tracker-backend:1.0.0`
- **Port**: 3000 (HTTP), 5001 (Firebase Emulator)
- **Working Directory**: `/app`
- **Entry Point**: `npm start`
- **Health Check**: Every 30s on port 3000
- **Environment Variables**: See `.env.example`

### Frontend Container (Flutter Web)
- **Image**: `habit-tracker-frontend:1.0.0`
- **Port**: 80 (HTTP)
- **Working Directory**: `/usr/share/nginx/html`
- **Web Server**: Nginx (Alpine)
- **Health Check**: Every 30s via HTTP GET
- **Features**:
  - Gzip compression enabled
  - SPA routing support
  - Security headers configured
  - Long expiration cache for static assets

## Docker Commands Reference

### View running containers
```bash
docker ps
docker ps -a  # Include stopped containers
```

### Stop containers
```bash
docker-compose stop
# or
docker stop habit-tracker-backend habit-tracker-frontend
```

### Remove containers
```bash
docker-compose down
# or
docker rm habit-tracker-backend habit-tracker-frontend
```

### View container logs
```bash
docker logs habit-tracker-backend
docker logs -f habit-tracker-frontend  # Follow logs
```

### Execute command in container
```bash
docker exec -it habit-tracker-backend node --version
docker exec -it habit-tracker-frontend wget --quiet --tries=1 --spider http://localhost/
```

### Clean up (Remove unused images and volumes)
```bash
docker system prune -a
```

## Troubleshooting

### Container fails to start
1. Check logs: `docker logs <container-name>`
2. Verify environment variables are set: `docker exec <container-name> env`
3. Ensure ports are not in use: `netstat -ano | findstr :3000` (Windows) or `lsof -i :3000` (Mac/Linux)

### Health check failing
- Check container logs for errors
- Verify the service is running correctly
- Try manually checking: `curl http://localhost:3000`

### Cannot connect between containers
- Ensure both containers are on the same network: `docker network ls`
- Use service names from docker-compose.yml, not localhost
- Check firewall settings

### Firebase connection issues
- Verify credentials in `.env` file
- Check FIREBASE_PRIVATE_KEY format (should be base64 encoded)
- Ensure Firebase project is active and accessible

## Deploying to Cloud

### Azure Container Registry
```bash
# Login to ACR
az acr login --name <registry-name>

# Tag images
docker tag habit-tracker-backend:1.0.0 <registry-name>.azurecr.io/habit-tracker-backend:1.0.0
docker tag habit-tracker-frontend:1.0.0 <registry-name>.azurecr.io/habit-tracker-frontend:1.0.0

# Push images
docker push <registry-name>.azurecr.io/habit-tracker-backend:1.0.0
docker push <registry-name>.azurecr.io/habit-tracker-frontend:1.0.0
```

### Docker Hub
```bash
# Login
docker login

# Tag images
docker tag habit-tracker-backend:1.0.0 <username>/habit-tracker-backend:1.0.0
docker tag habit-tracker-frontend:1.0.0 <username>/habit-tracker-frontend:1.0.0

# Push
docker push <username>/habit-tracker-backend:1.0.0
docker push <username>/habit-tracker-frontend:1.0.0
```

## Next Steps

1. **Build images**: `docker-compose build`
2. **Start containers**: `docker-compose up -d`
3. **Verify health**: `docker-compose ps`
4. **Access application**: http://localhost
5. **Push to registry**: `docker push <image-name>`
6. **Deploy to cloud**: Use Kubernetes, Azure Container Instances, or App Service

## Additional Resources

- [Docker Documentation](https://docs.docker.com/)
- [Docker Compose Documentation](https://docs.docker.com/compose/)
- [Firebase Cloud Functions with Docker](https://firebase.google.com/docs/functions/get-started)
- [Flutter Web Build Guide](https://flutter.dev/docs/get-started/web)
- [Nginx Documentation](https://nginx.org/en/docs/)
