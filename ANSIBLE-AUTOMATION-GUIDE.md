# Ansible Automation Guide

## 🎯 Overview

This guide covers using Ansible playbooks to automate the deployment and management of the Healthcare Records Management System.

**What Ansible Automates:**
- ✅ System configuration and setup
- ✅ Kubernetes cluster deployment
- ✅ Application deployment to Kubernetes
- ✅ Monitoring stack installation
- ✅ Rollback procedures

---

## 📋 Prerequisites

### Required Software

**Option 1: Windows with WSL (Recommended)**
```powershell
# Install WSL
wsl --install

# Inside WSL, install Ansible
sudo apt update
sudo apt install ansible python3-pip -y
pip3 install kubernetes
```

**Option 2: Windows with Python**
```powershell
# Install Python 3.9+
# Download from: https://www.python.org/downloads/

# Install Ansible
pip install ansible kubernetes
```

### Verify Installation

```bash
# Check Ansible version
ansible --version

# Check Python Kubernetes library
python -c "import kubernetes; print('OK')"
```

---

## 📁 Ansible Project Structure

```
ansible/
├── ansible.cfg              # Ansible configuration
├── inventory.yml            # Infrastructure inventory
├── site.yml                 # Main deployment playbook
├── deploy.yml               # Quick deployment playbook
├── rollback.yml             # Rollback playbook
└── roles/                   # Ansible roles
    ├── common/              # System setup
    ├── kubernetes/          # K8s cluster config
    └── monitoring/          # Monitoring setup
```

---

## 🔧 Configuration

### Step 1: Update Inventory

Edit `ansible/inventory.yml` with your server details:

```yaml
all:
  vars:
    ansible_user: ubuntu                    # SSH user
    ansible_python_interpreter: /usr/bin/python3
    
  children:
    kubernetes:
      children:
        master:
          hosts:
            k8s-master:
              ansible_host: 192.168.1.100   # Master node IP
              
        workers:
          hosts:
            k8s-worker-1:
              ansible_host: 192.168.1.101   # Worker node 1 IP
            k8s-worker-2:
              ansible_host: 192.168.1.102   # Worker node 2 IP
    
    monitoring:
      hosts:
        k8s-master:
          ansible_host: 192.168.1.100
```

**Update these values:**
- `ansible_host` - Your server IP addresses
- `ansible_user` - SSH username for servers
- Add/remove worker nodes as needed

### Step 2: Setup SSH Access

**Generate SSH key (if not exists):**
```bash
ssh-keygen -t ed25519 -C "ansible-automation"
```

**Copy SSH key to servers:**
```bash
# For each server
ssh-copy-id ubuntu@192.168.1.100
ssh-copy-id ubuntu@192.168.1.101
ssh-copy-id ubuntu@192.168.1.102
```

**Test SSH access:**
```bash
ssh ubuntu@192.168.1.100
```

### Step 3: Test Connectivity

```bash
cd d:\CICDPROJECT-main\ansible

# Test ping all servers
ansible -i inventory.yml all -m ping

# Expected output: SUCCESS for all hosts
```

---

## 🚀 Deployment Playbooks

### 1. Full Deployment (site.yml)

**What it does:**
- Installs system packages
- Configures Kubernetes cluster
- Deploys application
- Sets up monitoring

**Run:**
```bash
cd d:\CICDPROJECT-main

# Using Makefile
make ansible-deploy

# Or directly
cd ansible
ansible-playbook -i inventory.yml site.yml
```

**Duration:** ~15-30 minutes (first run)

### 2. Quick Deployment (deploy.yml)

**What it does:**
- Updates Docker images
- Restarts deployments
- Verifies rollout

**Run:**
```bash
cd d:\CICDPROJECT-main

# Using Makefile
make ansible-quick-deploy

# Or directly
cd ansible
ansible-playbook -i inventory.yml deploy.yml
```

**Duration:** ~2-5 minutes

**Use when:**
- Updating to new Docker images
- Restarting services
- Quick updates without full setup

### 3. Rollback (rollback.yml)

**What it does:**
- Rolls back to previous deployment
- Verifies rollback success

**Run:**
```bash
cd d:\CICDPROJECT-main

# Using Makefile
make ansible-rollback

# Or directly
cd ansible
ansible-playbook -i inventory.yml rollback.yml
```

**Duration:** ~2-3 minutes

---

## 📊 Playbook Details

### site.yml - Full Deployment

**Tasks performed:**

1. **Pre-tasks** (All hosts)
   - Update package cache
   - Install required packages (curl, wget, git, vim, htop)

2. **Common Role** (All hosts)
   - System configuration
   - User setup
   - Security hardening

3. **Kubernetes Role** (Kubernetes hosts)
   - Install Docker
   - Install kubectl
   - Configure kubeconfig

4. **Deploy Application** (Master node)
   - Create namespace
   - Apply ConfigMaps
   - Apply Secrets
   - Deploy PostgreSQL
   - Wait for PostgreSQL ready
   - Deploy Backend
   - Wait for Backend ready
   - Deploy Frontend
   - Deploy Ingress

5. **Monitoring Role** (Monitoring hosts)
   - Install Prometheus
   - Install Grafana
   - Configure dashboards

6. **Post-deployment Verification**
   - Check pod status
   - Display service endpoints

### deploy.yml - Quick Deployment

**Environment Variables:**
```bash
# Set before running
export DOCKER_HUB_USERNAME=pranavks28
export IMAGE_TAG=v2.0

# Then run
ansible-playbook -i inventory.yml deploy.yml
```

**Tasks:**
1. Update backend deployment image
2. Update frontend deployment image
3. Restart backend deployment
4. Restart frontend deployment
5. Wait for rollouts to complete
6. Display deployment status

### rollback.yml - Rollback

**Tasks:**
1. Rollback backend deployment
2. Rollback frontend deployment
3. Wait for rollback completion
4. Verify pod status
5. Display rollback status

---

## 🔍 Monitoring Playbook Execution

### Verbose Output

```bash
# Normal verbosity
ansible-playbook -i inventory.yml site.yml

# Verbose (-v)
ansible-playbook -i inventory.yml site.yml -v

# More verbose (-vv)
ansible-playbook -i inventory.yml site.yml -vv

# Debug level (-vvv)
ansible-playbook -i inventory.yml site.yml -vvv
```

### Check Mode (Dry Run)

```bash
# See what would change without making changes
ansible-playbook -i inventory.yml site.yml --check
```

### Limit to Specific Hosts

```bash
# Run only on master
ansible-playbook -i inventory.yml site.yml --limit master

# Run only on workers
ansible-playbook -i inventory.yml site.yml --limit workers
```

---

## 🎯 Common Use Cases

### Use Case 1: Initial Deployment

```bash
# 1. Configure inventory
vim ansible/inventory.yml

# 2. Test connectivity
make ansible-ping

# 3. Run full deployment
make ansible-deploy

# 4. Verify
kubectl get pods -n healthcare
```

### Use Case 2: Update Application

```bash
# 1. Build and push new Docker images
make docker-build docker-push

# 2. Quick deploy with Ansible
export IMAGE_TAG=latest
make ansible-quick-deploy

# 3. Verify
kubectl rollout status deployment/backend-deployment -n healthcare
```

### Use Case 3: Rollback After Bad Deploy

```bash
# 1. Detect issue
kubectl get pods -n healthcare

# 2. Rollback
make ansible-rollback

# 3. Verify
kubectl get pods -n healthcare
```

### Use Case 4: Scale Application

```bash
# Edit deployment playbook to change replicas
# Or use kubectl directly
kubectl scale deployment/backend-deployment --replicas=5 -n healthcare
```

---

## 🐛 Troubleshooting

### Connection Issues

**Error:** `Failed to connect to the host via ssh`

**Solutions:**
```bash
# 1. Test SSH manually
ssh ubuntu@192.168.1.100

# 2. Check SSH key
ssh-add -l

# 3. Verify inventory
ansible-inventory -i inventory.yml --list

# 4. Test with ping
ansible -i inventory.yml all -m ping
```

### Permission Denied

**Error:** `Permission denied (publickey)`

**Solutions:**
```bash
# 1. Copy SSH key again
ssh-copy-id ubuntu@192.168.1.100

# 2. Check SSH agent
eval $(ssh-agent)
ssh-add ~/.ssh/id_ed25519

# 3. Use password authentication (temporary)
ansible-playbook -i inventory.yml site.yml --ask-pass
```

### Kubernetes Module Not Found

**Error:** `kubernetes.core.k8s module not found`

**Solution:**
```bash
# Install Kubernetes collection
ansible-galaxy collection install kubernetes.core

# Install Python library
pip install kubernetes
```

### Playbook Fails Midway

**Recovery:**
```bash
# Ansible is idempotent - safe to re-run
ansible-playbook -i inventory.yml site.yml

# Or start from specific task
ansible-playbook -i inventory.yml site.yml --start-at-task="Deploy Backend"
```

---

## 🔐 Security Best Practices

### 1. Use Ansible Vault for Secrets

```bash
# Create encrypted file
ansible-vault create secrets.yml

# Edit encrypted file
ansible-vault edit secrets.yml

# Run playbook with vault
ansible-playbook -i inventory.yml site.yml --ask-vault-pass
```

### 2. Limit SSH Access

```bash
# Use specific SSH key
ansible-playbook -i inventory.yml site.yml --private-key=~/.ssh/ansible_key

# Use SSH config
# Add to ~/.ssh/config:
Host k8s-*
    User ubuntu
    IdentityFile ~/.ssh/ansible_key
```

### 3. Use Sudo Password

```bash
# Prompt for sudo password
ansible-playbook -i inventory.yml site.yml --ask-become-pass
```

---

## 📈 Advanced Usage

### Custom Variables

```bash
# Pass variables via command line
ansible-playbook -i inventory.yml deploy.yml \
  -e "docker_username=myuser" \
  -e "image_tag=v2.0"
```

### Tags

```bash
# Run only specific tags
ansible-playbook -i inventory.yml site.yml --tags "deploy"

# Skip specific tags
ansible-playbook -i inventory.yml site.yml --skip-tags "monitoring"
```

### Parallel Execution

```bash
# Run on 10 hosts in parallel (default is 5)
ansible-playbook -i inventory.yml site.yml -f 10
```

---

## 📚 Ansible Roles

### Common Role

**Location:** `ansible/roles/common/`

**Tasks:**
- System updates
- Package installation
- User management
- Security configuration

### Kubernetes Role

**Location:** `ansible/roles/kubernetes/`

**Tasks:**
- Docker installation
- kubectl installation
- Kubeconfig setup
- Cluster verification

### Monitoring Role

**Location:** `ansible/roles/monitoring/`

**Tasks:**
- Prometheus installation
- Grafana installation
- Dashboard configuration
- Alert setup

---

## ✅ Deployment Checklist

- [ ] Ansible installed
- [ ] Python kubernetes library installed
- [ ] Inventory file updated with server IPs
- [ ] SSH keys configured
- [ ] Connectivity tested (`ansible-ping`)
- [ ] Playbook executed successfully
- [ ] Application deployed and running
- [ ] Monitoring setup (optional)

---

## 🎯 Quick Reference

```bash
# Test connectivity
make ansible-ping

# Full deployment
make ansible-deploy

# Quick update
make ansible-quick-deploy

# Rollback
make ansible-rollback

# Custom playbook
cd ansible
ansible-playbook -i inventory.yml custom-playbook.yml
```

---

**Need Help?** Check the [Ansible Documentation](https://docs.ansible.com/) or review playbook logs for detailed error messages.
