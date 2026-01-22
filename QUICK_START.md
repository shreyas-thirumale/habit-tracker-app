# Quick Start Guide - Docker

## 🚀 Get Your Habit Tracker Running in 5 Minutes

### Step 1: Prepare Environment (1 min)
```bash
# Copy environment template
copy .env.example .env

# Edit .env and add your Firebase credentials
```

### Step 2: Start Application (1 min)
```bash
# Start all containers
docker-compose up -d

# Wait 10-15 seconds for services to initialize
```

### Step 3: Verify Services (1 min)
```bash
# Check container status
docker-compose ps

# Should see both services as "Up"
```

### Step 4: Access Application (1 min)
```
Frontend:  http://localhost
Backend:   http://localhost:3000
```

### Step 5: Monitor (ongoing)
```bash
# Watch logs in real-time
docker-compose logs -f

# Or specific service
docker logs -f habit-tracker-backend
docker logs -f habit-tracker-frontend
```

## 🛑 Stop Application
```bash
docker-compose stop    # Stop containers (keeps data)
docker-compose down    # Stop and remove containers
```

## ⚡ Useful Commands

```bash
# Rebuild images after code changes
docker-compose build

# Restart services
docker-compose restart

# Re-read .env file and restart
docker-compose down && docker-compose up -d

# Execute command in container
docker exec -it habit-tracker-backend npm logs

# Clean up everything (careful!)
docker system prune -a
```

## ❓ Common Issues

**"Ports already in use"**
- Change ports in docker-compose.yml
- Or stop other services using those ports

**"Firebase connection fails"**
- Check .env file has correct credentials
- Run: `docker logs habit-tracker-backend`

**"Blank page on frontend"**
- Check backend logs for errors
- Check browser console (F12) for errors
- Ensure backend is running and reachable

**"Build fails"**
- Ensure Docker daemon is running
- Run: `docker-compose build --no-cache`

## 📊 Monitoring

```bash
# Container stats in real-time
docker stats

# Inspect container
docker inspect habit-tracker-backend

# Network inspection
docker network ls
docker network inspect habit_tracker_app_habit-tracker-network
```

## 🔄 Rebuild After Code Changes

```bash
# Backend code changed
docker-compose build backend
docker-compose up backend -d

# Frontend code changed  
docker-compose build frontend
docker-compose up frontend -d

# Both changed
docker-compose build
docker-compose up -d
```

---

**For detailed information**, see [DOCKER_GUIDE.md](DOCKER_GUIDE.md)
