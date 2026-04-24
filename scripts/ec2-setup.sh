#!/usr/bin/env bash
# =============================================================================
# ec2-setup.sh – One-time setup for a fresh EC2 instance (Ubuntu 22.04+)
# =============================================================================
# Run: curl -sSL <raw-url> | sudo bash
# =============================================================================
set -euo pipefail

echo "═══════════════════════════════════════════════════"
echo "  EC2 Instance Setup for CI/CD Deployment"
echo "═══════════════════════════════════════════════════"

# 1. System updates
echo "▶ Updating system..."
apt-get update -y && apt-get upgrade -y

# 2. Install Docker
echo "▶ Installing Docker..."
apt-get install -y ca-certificates curl gnupg
install -m 0755 -d /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/ubuntu/gpg | gpg --dearmor -o /etc/apt/keyrings/docker.gpg
echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] \
  https://download.docker.com/linux/ubuntu $(. /etc/os-release && echo "$VERSION_CODENAME") stable" | \
  tee /etc/apt/sources.list.d/docker.list > /dev/null
apt-get update -y
apt-get install -y docker-ce docker-ce-cli containerd.io docker-compose-plugin

# 3. Allow deploy user to run Docker without sudo
echo "▶ Configuring deploy user..."
useradd -m -s /bin/bash deploy || true
usermod -aG docker deploy

# 4. Create app directory
echo "▶ Setting up /opt/app..."
mkdir -p /opt/app
cp /tmp/docker-compose.yml /opt/app/ 2>/dev/null || echo "(Copy docker-compose.yml to /opt/app manually)"
chown -R deploy:deploy /opt/app

# 5. Configure firewall
echo "▶ Configuring firewall..."
ufw allow 22/tcp    # SSH
ufw allow 80/tcp    # HTTP
ufw allow 443/tcp   # HTTPS
ufw allow 8080/tcp  # Backend API (direct, optional)
ufw --force enable

echo ""
echo "═══════════════════════════════════════════════════"
echo "  ✔ Setup complete!"
echo ""
echo "  Next steps:"
echo "  1. Copy docker-compose.yml to /opt/app/"
echo "  2. Create /opt/app/.env with DB_USER and DB_PASSWORD"
echo "  3. Add the deploy user's SSH key to GitHub Secrets"
echo "═══════════════════════════════════════════════════"
