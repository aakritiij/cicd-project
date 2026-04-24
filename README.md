# CI/CD Automation with GitHub Actions + AWS/Firebase

Complete CI/CD pipeline for a full-stack application: **React frontend on Firebase Hosting** and **Spring Boot backend on AWS EC2**, automated via GitHub Actions.

---

## Architecture Overview

```
 Developer pushes to main
          │
          ▼
 ┌─────────────────────┐
 │  GitHub Actions CI   │
 │  ┌───────┐ ┌──────┐ │
 │  │ Lint  │ │ Test │ │
 │  └───┬───┘ └──┬───┘ │
 │      └────┬───┘     │
 │           ▼         │
 │     Build Artifacts  │
 │  ┌────────┐┌───────┐│
 │  │React   ││Spring ││
 │  │Build   ││Boot   ││
 │  │        ││JAR +  ││
 │  │        ││Docker ││
 │  └───┬────┘└───┬───┘│
 └──────┼─────────┼────┘
        │         │
        ▼         ▼
 ┌──────────┐ ┌──────────────┐
 │ Firebase │ │  AWS EC2     │
 │ Hosting  │ │  (Docker     │
 │          │ │   Compose)   │
 │ Custom   │ │              │
 │ Domain   │ │  PostgreSQL  │
 │ + SSL    │ │  + Nginx     │
 └──────────┘ └──────────────┘
```

---

## File Structure

```
.github/workflows/
├── ci.yml                  # Part A: Basic CI on every push
├── build-artifacts.yml     # Part B: Build artifacts + Docker images
└── deploy.yml              # Part C: Full CI/CD pipeline

docker/
├── Dockerfile.frontend     # Multi-stage React → Nginx
├── Dockerfile.backend      # Multi-stage Maven → JRE
├── docker-compose.yml      # EC2 production stack
└── nginx.conf              # SPA routing for containerized frontend

frontend/
├── firebase.json           # Firebase Hosting config
└── .firebaserc             # Firebase project alias

scripts/
├── ec2-setup.sh            # One-time EC2 provisioning
└── firebase-custom-domain.sh  # Custom domain setup guide
```

---

## Quick Start

### 1. GitHub Repository Secrets

Go to **Settings → Secrets and variables → Actions** and add:

| Secret                      | Description                                |
|-----------------------------|--------------------------------------------|
| `EC2_HOST`                  | Public IP or hostname of your EC2 instance |
| `EC2_USER`                  | SSH username (e.g., `deploy`)              |
| `EC2_SSH_KEY`               | Private SSH key for EC2 access             |
| `FIREBASE_SERVICE_ACCOUNT`  | Firebase service account JSON              |
| `SLACK_WEBHOOK`             | (Optional) Slack webhook URL               |

Also add these **Variables** (Settings → Variables):

| Variable              | Example                          |
|-----------------------|----------------------------------|
| `FIREBASE_PROJECT_ID` | `my-app-12345`                  |
| `PRODUCTION_API_URL`  | `https://api.yourdomain.com`    |

### 2. Firebase Setup

```bash
# Install Firebase CLI
npm install -g firebase-tools

# Login and initialize
firebase login
firebase init hosting    # Select your project, set public dir to "build"

# Generate service account key for CI
# → Firebase Console → Project Settings → Service Accounts → Generate New Key
# → Paste the entire JSON as the FIREBASE_SERVICE_ACCOUNT secret
```

### 3. Custom Domain on Firebase

```bash
# Run the guided setup
chmod +x scripts/firebase-custom-domain.sh
./scripts/firebase-custom-domain.sh yourdomain.com
```

Then in Firebase Console: **Hosting → Add custom domain** and follow the DNS instructions.

### 4. AWS EC2 Setup

```bash
# SSH into your EC2 instance and run the setup script
scp scripts/ec2-setup.sh deploy@your-ec2-ip:/tmp/
ssh deploy@your-ec2-ip "sudo bash /tmp/ec2-setup.sh"

# Copy the docker-compose file
scp docker/docker-compose.yml deploy@your-ec2-ip:/opt/app/

# Create the environment file
ssh deploy@your-ec2-ip "cat > /opt/app/.env << EOF
DB_USER=appuser
DB_PASSWORD=your-secure-password
EOF"
```

---

## Workflow Details

### Part A – `ci.yml` (Every Push)
- **Triggers**: Every push to any branch, PRs to main/develop
- **Frontend**: npm ci → lint → test (with coverage) → build verification
- **Backend**: mvn test → mvn package verification
- **Purpose**: Fast feedback loop – "does it compile and pass tests?"

### Part B – `build-artifacts.yml` (Main/Develop Pushes)
- **Triggers**: Pushes to main or develop
- **Produces**: React build artifact, Spring Boot JAR artifact
- **Docker**: Builds and pushes images to GitHub Container Registry (ghcr.io)
- **Purpose**: Create deployable artifacts for any environment

### Part C – `deploy.yml` (Merge to Main)
- **Triggers**: Push to main (i.e., merged PRs), manual dispatch
- **Stage 1**: Full test suite for both frontend and backend
- **Stage 2**: Deploy backend to EC2 (SSH + Docker), frontend to Firebase
- **Stage 3**: Health checks + Slack notification
- **Purpose**: Zero-touch production deployment

---

## Custom Domain DNS Records

After adding your domain in Firebase Console, configure your DNS provider:

| Type  | Name             | Value                        |
|-------|------------------|------------------------------|
| A     | @                | *(IP from Firebase Console)* |
| A     | @                | *(IP from Firebase Console)* |
| CNAME | www              | yourdomain.com               |
| TXT   | _acme-challenge  | *(Token from Firebase)*      |

Firebase automatically provisions an SSL certificate once DNS propagates.

---

## Troubleshooting

**Build fails on `npm test`**: Ensure `CI=true` is set so tests run in non-interactive mode.

**Docker push fails**: Check that the workflow has `packages: write` permission and the GITHUB_TOKEN is passed correctly.

**EC2 SSH fails**: Verify the SSH key format (should start with `-----BEGIN OPENSSH PRIVATE KEY-----`), and that the security group allows inbound SSH (port 22).

**Firebase deploy fails**: Ensure the service account JSON is the *complete* JSON (not just the key), and the project ID matches.

**Custom domain not working**: DNS propagation can take up to 48 hours. Use `dig yourdomain.com` to verify A records are pointing to Firebase IPs.
