# 🚀 How to Run the Healthcare Application

## Quick Start (Easiest Method)

### Option 1: Using the Startup Script

```powershell
# Navigate to project directory
cd d:\CICDPROJECT-main

# Run the startup script
.\start-app.ps1
```

The script will:
- Check Docker status
- Build all images
- Start all services
- Show status and access URLs
- Open browser automatically

---

### Option 2: Manual Docker Compose

```powershell
# Navigate to project directory
cd d:\CICDPROJECT-main

# Start all services (builds images if needed)
docker compose up -d --build

# Wait 30-60 seconds for services to start

# Check status
docker compose ps

# View logs
docker compose logs -f
```

---

## Access the Application

Once services are running:

### 🌐 URLs
- **Frontend:** http://localhost
- **Backend API:** http://localhost:8080
- **API Documentation:** http://localhost:8080/swagger-ui/index.html
- **Database:** localhost:5432

### 🔑 Default Login Credentials

**Admin Dashboard:**
- Email: `admin@health.com`
- Password: `admin123`

**Doctor Dashboard:**
- Email: `doctor@health.com`
- Password: `doctor123`

**Patient Dashboard:**
- Email: `patient@health.com`
- Password: `patient123`

---

## Verify Services are Running

```powershell
# Check all containers
docker compose ps

# Should show 3 services:
# - healthcare-postgres (healthy)
# - healthcare-backend (healthy)
# - healthcare-frontend (healthy)
```

---

## Useful Commands

### View Logs
```powershell
# All services
docker compose logs -f

# Specific service
docker compose logs -f backend
docker compose logs -f frontend
docker compose logs -f postgres
```

### Stop Services
```powershell
# Stop all services
docker compose down

# Stop and remove volumes (clean slate)
docker compose down -v
```

### Restart Services
```powershell
# Restart all
docker compose restart

# Restart specific service
docker compose restart backend
```

### Rebuild After Code Changes
```powershell
# Rebuild and restart
docker compose up -d --build

# Rebuild specific service
docker compose up -d --build backend
```

---

## Troubleshooting

### Services Won't Start

**Check Docker is running:**
```powershell
docker info
```

**Check for port conflicts:**
```powershell
# Check if ports are in use
netstat -ano | findstr :80
netstat -ano | findstr :8080
netstat -ano | findstr :5432
```

### Backend Won't Connect to Database

**Check PostgreSQL is healthy:**
```powershell
docker compose ps postgres

# Should show "healthy" status
```

**View backend logs:**
```powershell
docker compose logs backend
```

### Frontend Shows Connection Error

**Check backend is running:**
```powershell
# Test backend health
curl http://localhost:8080/actuator/health

# Should return: {"status":"UP"}
```

### Build Takes Too Long

**First build is slow (5-10 minutes):**
- Backend downloads Maven dependencies
- Frontend installs npm packages
- Subsequent builds are much faster (cached layers)

---

## What Each Service Does

### PostgreSQL (Port 5432)
- Database for storing all application data
- Users, visits, medical records
- Persistent storage with Docker volume

### Backend (Port 8080)
- Spring Boot REST API
- Handles authentication
- Business logic
- Database operations

### Frontend (Port 80)
- React single-page application
- User interface
- Served by Nginx
- Connects to backend API

---

## Development Workflow

### 1. Start Services
```powershell
docker compose up -d
```

### 2. Make Code Changes
- Edit files in `backend/` or `frontend/`

### 3. Rebuild Changed Service
```powershell
# If backend changed
docker compose up -d --build backend

# If frontend changed
docker compose up -d --build frontend
```

### 4. View Logs
```powershell
docker compose logs -f
```

### 5. Stop When Done
```powershell
docker compose down
```

---

## Alternative: Run Without Docker

### Backend (Terminal 1)
```powershell
cd backend
mvnw spring-boot:run
```

### Frontend (Terminal 2)
```powershell
cd frontend
npm install
npm run dev
```

### Database
- Install PostgreSQL locally
- Create database: `healthrecords`
- User: `healthuser` / Password: `healthpass123`

---

## Next Steps

1. **Start the application** using one of the methods above
2. **Open browser** to http://localhost
3. **Login** with default credentials
4. **Explore** the admin, doctor, and patient dashboards

---

## Need Help?

**Check service status:**
```powershell
docker compose ps
```

**View all logs:**
```powershell
docker compose logs
```

**Clean restart:**
```powershell
docker compose down -v
docker compose up -d --build
```

---

**Ready to start?** Run: `.\start-app.ps1` or `docker compose up -d --build`
