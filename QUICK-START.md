# 🚀 CI/CD Pipeline - Quick Start Guide

## ⚡ Fastest Way to Get Started

### Prerequisites
- GitHub account with repository access
- Docker Hub account
- Git installed

### 3-Step Activation

#### Step 1: Add GitHub Secrets (5 minutes)

1. **Get Docker Hub Token**
   - Visit: https://hub.docker.com/settings/security
   - Click "New Access Token"
   - Name: `github-actions-cicd`
   - Permissions: Read, Write, Delete
   - **Copy the token immediately!**

2. **Add to GitHub**
   - Go to: `https://github.com/YOUR_USERNAME/YOUR_REPO/settings/secrets/actions`
   - Add secret: `DOCKER_HUB_USERNAME` = your Docker Hub username
   - Add secret: `DOCKER_HUB_TOKEN` = token from step 1

#### Step 2: Trigger Pipeline (1 minute)

```powershell
cd d:\CICDPROJECT-main
echo "" >> README.md
git add README.md
git commit -m "Activate CI/CD"
git push origin main
```

#### Step 3: Verify (2 minutes)

- Go to: GitHub → Actions tab
- Watch workflow complete
- Check Docker Hub for images

---

## 📋 What's Included

### ✅ GitHub Actions CI/CD
- Automated testing
- Docker image builds
- Push to Docker Hub
- Kubernetes deployment (optional)

### ✅ Docker Configuration
- Backend: Spring Boot multi-stage build
- Frontend: React + Nginx multi-stage build
- Optimized for production

### ✅ Kubernetes Manifests
- Namespace, ConfigMaps, Secrets
- PostgreSQL with persistent storage
- Backend deployment (2-5 replicas, auto-scaling)
- Frontend deployment (2-5 replicas, auto-scaling)
- Ingress configuration

### ✅ Ansible Automation
- Full deployment playbook
- Quick update playbook
- Rollback playbook

### ✅ Documentation
- GitHub Actions setup guide
- Kubernetes deployment guide
- Ansible automation guide
- Complete walkthrough

---

## 🎯 Common Commands

### Docker Compose (Local Testing)
```powershell
# Start all services
docker-compose up -d

# View logs
docker-compose logs -f

# Stop services
docker-compose down
```

### Kubernetes Deployment
```powershell
# Deploy to Kubernetes
make k8s-deploy

# Check status
make k8s-status

# View logs
make k8s-logs-backend
```

### Ansible Automation
```powershell
# Full deployment
make ansible-deploy

# Quick update
make ansible-quick-deploy

# Rollback
make ansible-rollback
```

---

## 📚 Detailed Guides

- **GitHub Actions:** [`GITHUB-ACTIONS-SETUP.md`](GITHUB-ACTIONS-SETUP.md)
- **Kubernetes:** [`KUBERNETES-DEPLOYMENT-GUIDE.md`](KUBERNETES-DEPLOYMENT-GUIDE.md)
- **Ansible:** [`ANSIBLE-AUTOMATION-GUIDE.md`](ANSIBLE-AUTOMATION-GUIDE.md)
- **Complete Walkthrough:** See walkthrough.md artifact

---

## 🆘 Need Help?

```powershell
# Show all available commands
make help

# Test Docker
docker --version
docker-compose --version

# Test Kubernetes
kubectl version
kubectl cluster-info

# Test Ansible
ansible --version
```

---

## ✅ Success Criteria

- [ ] GitHub secrets added
- [ ] Pipeline triggered and completed
- [ ] Docker images in Docker Hub
- [ ] Application runs locally (docker-compose)
- [ ] (Optional) Deployed to Kubernetes

---

**Time to Complete:** 10-15 minutes
**Difficulty:** Easy (with guides)
**Status:** Production Ready
