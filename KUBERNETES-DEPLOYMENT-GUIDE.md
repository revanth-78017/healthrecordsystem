# Kubernetes Deployment Guide

## 🎯 Overview

This guide covers deploying the Healthcare Records Management System to Kubernetes using the provided manifests.

**Deployment Options:**
1. **Local Kubernetes** - Minikube, Kind, Docker Desktop
2. **Cloud Kubernetes** - AWS EKS, Google GKE, Azure AKS
3. **Manual Deployment** - Using kubectl commands
4. **Automated Deployment** - Using Ansible playbooks

---

## 📋 Prerequisites

### Required Tools
- `kubectl` - Kubernetes command-line tool
- Kubernetes cluster (running and accessible)
- Docker images pushed to Docker Hub

### Verify Prerequisites

```powershell
# Check kubectl is installed
kubectl version --client

# Check cluster access
kubectl cluster-info

# Check Docker images exist
# Visit: https://hub.docker.com/u/YOUR_USERNAME
```

---

## 🚀 Quick Start - Local Kubernetes

### Option 1: Using Makefile (Recommended)

```powershell
cd d:\CICDPROJECT-main

# Deploy everything
make k8s-deploy

# Check status
make k8s-status

# View logs
make k8s-logs-backend
make k8s-logs-frontend
```

### Option 2: Manual kubectl Commands

```powershell
cd d:\CICDPROJECT-main

# Create namespace
kubectl apply -f k8s/namespace.yaml

# Apply ConfigMaps and Secrets
kubectl apply -f k8s/configmap.yaml
kubectl apply -f k8s/secrets-local.yaml

# Deploy PostgreSQL
kubectl apply -f k8s/postgres-deployment.yaml

# Wait for PostgreSQL to be ready (30 seconds)
timeout /t 30

# Deploy Backend
kubectl apply -f k8s/backend-deployment.yaml

# Deploy Frontend
kubectl apply -f k8s/frontend-deployment.yaml

# Deploy Ingress
kubectl apply -f k8s/ingress.yaml
```

---

## 🔍 Verify Deployment

### Check All Resources

```powershell
# View all resources in healthcare namespace
kubectl get all -n healthcare

# Expected output:
# - 1 postgres pod (Running)
# - 2 backend pods (Running)
# - 2 frontend pods (Running)
# - 3 services (ClusterIP)
# - 3 deployments
# - 3 replicasets
```

### Check Pod Status

```powershell
# Watch pods until all are Running
kubectl get pods -n healthcare -w

# Describe a pod if issues
kubectl describe pod POD_NAME -n healthcare
```

### Check Services

```powershell
# List services
kubectl get svc -n healthcare

# Expected services:
# - postgres-service (5432)
# - backend-service (8080)
# - frontend-service (80)
```

### Check Deployments

```powershell
# Check deployment status
kubectl get deployments -n healthcare

# Check rollout status
kubectl rollout status deployment/backend-deployment -n healthcare
kubectl rollout status deployment/frontend-deployment -n healthcare
```

---

## 🌐 Access the Application

### Method 1: Port Forwarding (Easiest)

```powershell
# Forward frontend service to localhost
kubectl port-forward -n healthcare svc/frontend-service 8080:80

# Access application at: http://localhost:8080
```

### Method 2: Using Ingress (Production)

**For Minikube:**
```powershell
# Enable ingress addon
minikube addons enable ingress

# Get minikube IP
minikube ip

# Add to hosts file (as Administrator)
# C:\Windows\System32\drivers\etc\hosts
# Add line: <MINIKUBE_IP> healthcare.local

# Access at: http://healthcare.local
```

**For Cloud Kubernetes:**
```powershell
# Get ingress external IP
kubectl get ingress -n healthcare

# Access using the EXTERNAL-IP shown
```

### Method 3: NodePort (Alternative)

Edit frontend service to use NodePort:
```powershell
kubectl patch svc frontend-service -n healthcare -p '{"spec":{"type":"NodePort"}}'

# Get the NodePort
kubectl get svc frontend-service -n healthcare

# Access at: http://<NODE_IP>:<NODE_PORT>
```

---

## 📊 Monitoring and Logs

### View Logs

```powershell
# Backend logs
kubectl logs -f -l app=backend -n healthcare

# Frontend logs
kubectl logs -f -l app=frontend -n healthcare

# PostgreSQL logs
kubectl logs -f -l app=postgres -n healthcare

# All pods
kubectl logs -f --all-containers=true -n healthcare
```

### Check Events

```powershell
# Recent events in namespace
kubectl get events -n healthcare --sort-by='.lastTimestamp'

# Watch events
kubectl get events -n healthcare -w
```

### Resource Usage

```powershell
# Pod resource usage
kubectl top pods -n healthcare

# Node resource usage
kubectl top nodes
```

---

## 🔄 Update Deployment

### Update Image Version

```powershell
# Update backend image
kubectl set image deployment/backend-deployment backend=pranavks28/healthcare-backend:v2.0 -n healthcare

# Update frontend image
kubectl set image deployment/frontend-deployment frontend=pranavks28/healthcare-frontend:v2.0 -n healthcare

# Check rollout status
kubectl rollout status deployment/backend-deployment -n healthcare
```

### Restart Deployment

```powershell
# Restart backend
kubectl rollout restart deployment/backend-deployment -n healthcare

# Restart frontend
kubectl rollout restart deployment/frontend-deployment -n healthcare
```

### Rollback Deployment

```powershell
# Rollback to previous version
kubectl rollout undo deployment/backend-deployment -n healthcare

# Rollback to specific revision
kubectl rollout undo deployment/backend-deployment --to-revision=2 -n healthcare

# Check rollout history
kubectl rollout history deployment/backend-deployment -n healthcare
```

---

## 🔧 Scaling

### Manual Scaling

```powershell
# Scale backend to 3 replicas
kubectl scale deployment/backend-deployment --replicas=3 -n healthcare

# Scale frontend to 4 replicas
kubectl scale deployment/frontend-deployment --replicas=4 -n healthcare
```

### Auto-Scaling (HPA)

The deployments include HorizontalPodAutoscaler (HPA):

```powershell
# Check HPA status
kubectl get hpa -n healthcare

# Describe HPA
kubectl describe hpa backend-hpa -n healthcare
```

**HPA Configuration:**
- **Min Replicas:** 2
- **Max Replicas:** 5
- **Target CPU:** 70%
- **Target Memory:** 80%

---

## 🗄️ Database Management

### Access PostgreSQL

```powershell
# Get PostgreSQL pod name
kubectl get pods -n healthcare -l app=postgres

# Connect to PostgreSQL
kubectl exec -it POD_NAME -n healthcare -- psql -U healthuser -d healthrecords

# Or use Makefile
make shell-postgres
```

### Backup Database

```powershell
# Backup to local file
kubectl exec POD_NAME -n healthcare -- pg_dump -U healthuser healthrecords > backup.sql

# Restore from backup
kubectl exec -i POD_NAME -n healthcare -- psql -U healthuser healthrecords < backup.sql
```

---

## 🐛 Troubleshooting

### Pods Not Starting

**Check pod status:**
```powershell
kubectl get pods -n healthcare
kubectl describe pod POD_NAME -n healthcare
```

**Common issues:**
1. **ImagePullBackOff** - Docker image not found
   - Verify image exists in Docker Hub
   - Check image name and tag in deployment

2. **CrashLoopBackOff** - Application crashing
   - Check logs: `kubectl logs POD_NAME -n healthcare`
   - Verify environment variables
   - Check database connectivity

3. **Pending** - Resource constraints
   - Check node resources: `kubectl top nodes`
   - Check events: `kubectl get events -n healthcare`

### Backend Can't Connect to Database

**Check:**
1. PostgreSQL pod is running
2. Service is accessible
3. Credentials are correct

```powershell
# Test database connectivity from backend pod
kubectl exec -it BACKEND_POD -n healthcare -- nc -zv postgres-service 5432
```

### Ingress Not Working

```powershell
# Check ingress status
kubectl get ingress -n healthcare
kubectl describe ingress healthcare-ingress -n healthcare

# For Minikube, ensure ingress addon is enabled
minikube addons list
minikube addons enable ingress
```

### Out of Resources

```powershell
# Check resource usage
kubectl top nodes
kubectl top pods -n healthcare

# Reduce resource requests in deployment files
# Edit: k8s/backend-deployment.yaml
# Lower memory/cpu requests and limits
```

---

## 🧹 Cleanup

### Delete Application

```powershell
# Delete all resources
kubectl delete -f k8s/ -n healthcare

# Or use Makefile
make k8s-delete

# Delete namespace (removes everything)
kubectl delete namespace healthcare
```

### Reset Everything

```powershell
# Using Makefile
make reset

# This will:
# - Delete Kubernetes resources
# - Stop docker-compose
# - Remove volumes
```

---

## 🤖 Automated Deployment with Ansible

### Prerequisites

```powershell
# Install Ansible (requires WSL or Python)
pip install ansible kubernetes

# Install Kubernetes collection
ansible-galaxy collection install kubernetes.core
```

### Update Inventory

Edit `ansible/inventory.yml` with your cluster details:

```yaml
all:
  children:
    kubernetes:
      children:
        master:
          hosts:
            k8s-master:
              ansible_host: YOUR_MASTER_IP
              ansible_user: YOUR_USER
```

### Deploy with Ansible

```powershell
cd d:\CICDPROJECT-main

# Full deployment
make ansible-deploy

# Quick deployment (update images only)
make ansible-quick-deploy

# Rollback
make ansible-rollback

# Test connectivity
make ansible-ping
```

---

## 📈 Production Considerations

### Security

1. **Update Secrets**
   - Change default passwords
   - Use strong JWT secret
   - Consider using external secret management (Vault, AWS Secrets Manager)

2. **Network Policies**
   - Implement network policies to restrict pod communication
   - Use TLS for ingress

3. **RBAC**
   - Configure proper role-based access control
   - Use service accounts with minimal permissions

### High Availability

1. **Multi-Node Cluster**
   - Deploy to cluster with multiple nodes
   - Ensure pod anti-affinity for critical services

2. **Database**
   - Use managed database service (AWS RDS, Cloud SQL)
   - Or setup PostgreSQL with replication

3. **Backup Strategy**
   - Regular database backups
   - Persistent volume snapshots

### Monitoring

```powershell
# Setup monitoring stack
make monitor-setup

# Access Grafana
make monitor-port-forward

# Grafana: http://localhost:3000 (admin/admin123)
# Prometheus: http://localhost:9090
```

---

## 📚 Additional Resources

- [Kubernetes Documentation](https://kubernetes.io/docs/)
- [kubectl Cheat Sheet](https://kubernetes.io/docs/reference/kubectl/cheatsheet/)
- [Kubernetes Best Practices](https://kubernetes.io/docs/concepts/configuration/overview/)

---

## ✅ Deployment Checklist

- [ ] Kubernetes cluster is running
- [ ] kubectl configured and working
- [ ] Docker images pushed to Docker Hub
- [ ] Namespace created
- [ ] ConfigMaps applied
- [ ] Secrets applied (with strong passwords)
- [ ] PostgreSQL deployed and running
- [ ] Backend deployed and healthy
- [ ] Frontend deployed and healthy
- [ ] Ingress configured
- [ ] Application accessible
- [ ] Monitoring setup (optional)

---

**Need Help?** Check the troubleshooting section or run `make help` for available commands.
