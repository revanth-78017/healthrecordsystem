# GitHub Actions CI/CD Setup Guide

## 🎯 Quick Overview

This guide will help you activate the automated CI/CD pipeline that:
- ✅ Automatically tests your code on every push
- ✅ Builds Docker images for backend and frontend
- ✅ Pushes images to Docker Hub
- ✅ (Optional) Deploys to Kubernetes cluster

**Time Required:** 10-15 minutes

---

## 📋 Prerequisites

1. **GitHub Account** - You need admin access to your repository
2. **Docker Hub Account** - Free account at [hub.docker.com](https://hub.docker.com)
3. **Git Repository** - Your code should be pushed to GitHub

---

## 🔐 Step 1: Create Docker Hub Access Token

### 1.1 Login to Docker Hub
Go to: [https://hub.docker.com](https://hub.docker.com)

### 1.2 Navigate to Security Settings
- Click your profile icon (top right)
- Select **"Account Settings"**
- Click **"Security"** in the left sidebar
- Or go directly to: [https://hub.docker.com/settings/security](https://hub.docker.com/settings/security)

### 1.3 Generate New Access Token
1. Click **"New Access Token"** button
2. **Description:** `github-actions-cicd`
3. **Access permissions:** Select **"Read, Write, Delete"**
4. Click **"Generate"**

### 1.4 Copy Your Token
> [!CAUTION]
> **IMPORTANT:** Copy the token immediately! You won't be able to see it again.

```
Example token: dckr_pat_1234567890abcdefghijklmnop
```

Keep this token safe - you'll need it in the next step.

---

## 🔑 Step 2: Add GitHub Secrets

### 2.1 Navigate to Repository Secrets
Go to your repository on GitHub, then:
- Click **"Settings"** tab
- Click **"Secrets and variables"** → **"Actions"** (left sidebar)
- Or go directly to: `https://github.com/YOUR_USERNAME/YOUR_REPO/settings/secrets/actions`

### 2.2 Add First Secret: DOCKER_HUB_USERNAME

1. Click **"New repository secret"** (green button)
2. Fill in the form:
   - **Name:** `DOCKER_HUB_USERNAME`
   - **Secret:** Your Docker Hub username (e.g., `pranavks28`)
3. Click **"Add secret"**

### 2.3 Add Second Secret: DOCKER_HUB_TOKEN

1. Click **"New repository secret"** again
2. Fill in the form:
   - **Name:** `DOCKER_HUB_TOKEN`
   - **Secret:** Paste the token you copied from Docker Hub
3. Click **"Add secret"**

### 2.4 Verify Secrets Added

You should now see both secrets listed:
- ✅ `DOCKER_HUB_USERNAME`
- ✅ `DOCKER_HUB_TOKEN`

> [!NOTE]
> Secret values are hidden for security. You'll only see the names.

---

## 🚀 Step 3: Trigger the CI/CD Pipeline

### Option A: Push a Commit (Recommended)

```bash
# Navigate to your project
cd d:\CICDPROJECT-main

# Make a small change
echo "" >> README.md

# Commit and push
git add README.md
git commit -m "Activate CI/CD pipeline"
git push origin main
```

### Option B: Manual Workflow Trigger

1. Go to your repository on GitHub
2. Click **"Actions"** tab
3. Select **"CI/CD Pipeline"** workflow
4. Click **"Run workflow"** button
5. Select branch: `main`
6. Click **"Run workflow"**

---

## 📊 Step 4: Monitor Pipeline Execution

### 4.1 View Workflow Run
1. Go to **"Actions"** tab in your repository
2. You'll see a new workflow run starting
3. Click on the workflow run to see details

### 4.2 Expected Workflow Jobs

The pipeline runs 5 jobs in sequence:

```mermaid
graph LR
    A[Test Backend] --> C[Build Backend Image]
    B[Test Frontend] --> D[Build Frontend Image]
    C --> E[Deploy to Kubernetes]
    D --> E
    E --> F[Ansible Automation]
```

**Job Details:**

1. **Test Backend** (~3-5 minutes)
   - Sets up Java 17
   - Runs Maven tests
   - Builds JAR file

2. **Test Frontend** (~2-3 minutes)
   - Sets up Node.js 18
   - Installs dependencies
   - Builds React app

3. **Build and Push Backend Image** (~5-7 minutes)
   - Builds Docker image
   - Pushes to Docker Hub
   - Multi-platform build (amd64, arm64)

4. **Build and Push Frontend Image** (~3-5 minutes)
   - Builds Docker image with Nginx
   - Pushes to Docker Hub
   - Multi-platform build (amd64, arm64)

5. **Deploy to Kubernetes** (Optional - skipped if KUBE_CONFIG not set)
   - Updates Kubernetes deployments
   - Verifies rollout status

6. **Ansible Automation** (Optional - skipped if SSH_PRIVATE_KEY not set)
   - Runs Ansible playbooks
   - Automates deployment tasks

### 4.3 Success Indicators

✅ **All jobs complete with green checkmarks**
✅ **Docker images appear in Docker Hub**
✅ **No error messages in logs**

---

## 🐳 Step 5: Verify Docker Hub Images

### 5.1 Check Docker Hub
1. Go to [https://hub.docker.com](https://hub.docker.com)
2. Login to your account
3. Click **"Repositories"**

### 5.2 Expected Repositories
You should see two new repositories:
- `your-username/healthcare-backend`
- `your-username/healthcare-frontend`

### 5.3 Check Image Tags
Each repository should have tags:
- `latest` - Latest build from main branch
- `main-abc1234` - Git commit SHA tag
- `main` - Branch tag

---

## ✅ Verification Checklist

- [ ] Docker Hub access token created
- [ ] GitHub secrets added (DOCKER_HUB_USERNAME, DOCKER_HUB_TOKEN)
- [ ] Workflow triggered (via push or manual)
- [ ] All workflow jobs completed successfully
- [ ] Docker images visible in Docker Hub
- [ ] Images have correct tags

---

## 🔧 Optional: Add Kubernetes Deployment

If you want automated Kubernetes deployment, add one more secret:

### Get Your Kubeconfig

```bash
# For local Kubernetes (minikube, kind, etc.)
cat ~/.kube/config | base64

# For Windows PowerShell
[Convert]::ToBase64String([System.Text.Encoding]::UTF8.GetBytes((Get-Content -Raw ~/.kube/config)))
```

### Add KUBE_CONFIG Secret

1. Go to repository **Settings** → **Secrets and variables** → **Actions**
2. Click **"New repository secret"**
3. **Name:** `KUBE_CONFIG`
4. **Secret:** Paste the base64 encoded kubeconfig
5. Click **"Add secret"**

Now the pipeline will automatically deploy to your Kubernetes cluster!

---

## 🐛 Troubleshooting

### Pipeline Fails at "Login to Docker Hub"

**Error:** `Error: Cannot perform an interactive login from a non TTY device`

**Solution:** 
- Verify `DOCKER_HUB_TOKEN` is correct
- Regenerate token if needed
- Ensure token has "Read, Write, Delete" permissions

### Pipeline Fails at "Build and Push"

**Error:** `denied: requested access to the resource is denied`

**Solution:**
- Verify `DOCKER_HUB_USERNAME` matches your Docker Hub username exactly
- Check username is lowercase
- Ensure repository exists or Docker Hub can create it

### Images Not Appearing in Docker Hub

**Possible Causes:**
1. Workflow didn't run (check Actions tab)
2. Build job was skipped (only runs on push to main branch)
3. Docker Hub credentials incorrect

**Check:**
```bash
# View workflow logs in GitHub Actions
# Look for "Build and Push Backend Image" job
# Check for any error messages
```

### Kubernetes Deployment Fails

**Error:** `error: You must be logged in to the server (Unauthorized)`

**Solution:**
- Verify `KUBE_CONFIG` is base64 encoded correctly
- Ensure kubeconfig has valid credentials
- Check cluster is accessible

---

## 🎯 What Happens on Every Push

Once configured, every push to `main` branch automatically:

1. **Tests** - Runs all backend and frontend tests
2. **Builds** - Creates optimized Docker images
3. **Pushes** - Uploads images to Docker Hub
4. **Tags** - Creates multiple tags (latest, commit SHA, branch)
5. **Deploys** - (Optional) Updates Kubernetes cluster

---

## 📚 Additional Resources

### GitHub Actions Documentation
- [GitHub Actions Docs](https://docs.github.com/en/actions)
- [Workflow Syntax](https://docs.github.com/en/actions/reference/workflow-syntax-for-github-actions)

### Docker Documentation
- [Docker Hub](https://docs.docker.com/docker-hub/)
- [Access Tokens](https://docs.docker.com/docker-hub/access-tokens/)

### Project Documentation
- [README.md](README.md) - Project overview
- [DEPLOYMENT.md](DEPLOYMENT.md) - Deployment guide
- [CICD-SETUP.md](CICD-SETUP.md) - Detailed CI/CD configuration

---

## 🎉 Success!

Your CI/CD pipeline is now active! Every code change will automatically:
- ✅ Be tested
- ✅ Be built into Docker images
- ✅ Be pushed to Docker Hub
- ✅ Be ready for deployment

**Next Steps:**
1. Test the pipeline by making a code change
2. Monitor the workflow execution
3. Check Docker Hub for new images
4. (Optional) Setup Kubernetes deployment
5. (Optional) Configure Ansible automation

---

**Need Help?** Check the troubleshooting section or review the workflow logs in GitHub Actions.
