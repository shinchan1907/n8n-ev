#!/bin/bash

# Initialization script for Evolution API + n8n Docker Setup
# Run this on a fresh Lightsail instance

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${GREEN}==================================================${NC}"
echo -e "${GREEN}Evolution API + n8n Docker Setup${NC}"
echo -e "${GREEN}==================================================${NC}"
echo ""

# Check if running as root
if [ "$EUID" -ne 0 ]; then 
    echo -e "${RED}Please run as root (use sudo)${NC}"
    exit 1
fi

echo -e "${YELLOW}Step 1: Updating system packages...${NC}"
apt-get update
apt-get upgrade -y

echo -e "${YELLOW}Step 2: Installing required packages...${NC}"
apt-get install -y \
    curl \
    wget \
    git \
    ufw \
    apt-transport-https \
    ca-certificates \
    gnupg \
    lsb-release

echo -e "${YELLOW}Step 3: Installing Docker...${NC}"
if ! command -v docker &> /dev/null; then
    curl -fsSL https://get.docker.com -o get-docker.sh
    sh get-docker.sh
    rm get-docker.sh
    
    # Add current user to docker group
    if [ -n "$SUDO_USER" ]; then
        usermod -aG docker $SUDO_USER
    fi
    
    echo -e "${GREEN}✓ Docker installed${NC}"
else
    echo -e "${BLUE}Docker already installed${NC}"
fi

echo -e "${YELLOW}Step 4: Installing Docker Compose...${NC}"
if ! command -v docker-compose &> /dev/null; then
    DOCKER_COMPOSE_VERSION=$(curl -s https://api.github.com/repos/docker/compose/releases/latest | grep 'tag_name' | cut -d\" -f4)
    curl -L "https://github.com/docker/compose/releases/download/${DOCKER_COMPOSE_VERSION}/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
    chmod +x /usr/local/bin/docker-compose
    echo -e "${GREEN}✓ Docker Compose installed${NC}"
else
    echo -e "${BLUE}Docker Compose already installed${NC}"
fi

echo -e "${YELLOW}Step 5: Configuring firewall...${NC}"
ufw --force enable
ufw allow 22/tcp    # SSH
ufw allow 80/tcp    # HTTP
ufw allow 443/tcp   # HTTPS
echo -e "${GREEN}✓ Firewall configured${NC}"

echo -e "${YELLOW}Step 6: Creating necessary directories...${NC}"
mkdir -p nginx/logs
mkdir -p backups
echo -e "${GREEN}✓ Directories created${NC}"

echo -e "${YELLOW}Step 7: Setting permissions...${NC}"
chmod +x setup-cloudflare.sh generate-keys.sh deploy.sh backup.sh update.sh
if [ -f "init.sh" ]; then
    chmod +x init.sh
fi
echo -e "${GREEN}✓ Permissions set${NC}"

echo ""
echo -e "${GREEN}==================================================${NC}"
echo -e "${GREEN}Installation Complete!${NC}"
echo -e "${GREEN}==================================================${NC}"
echo ""
echo -e "${YELLOW}Next steps:${NC}"
echo ""
echo "1. Logout and login again to apply docker group changes:"
echo "   exit"
echo ""
echo "2. Configure your environment:"
echo "   cp env.example .env"
echo "   bash generate-keys.sh"
echo "   nano .env"
echo ""
echo "3. Configure Cloudflare DNS:"
echo "   bash setup-cloudflare.sh"
echo "   Follow the instructions to set up DNS in Cloudflare dashboard"
echo ""
echo "4. Deploy services:"
echo "   bash deploy.sh"
echo ""
echo "5. Check status:"
echo "   docker-compose ps"
echo "   docker-compose logs -f"
echo ""
echo -e "${BLUE}After Cloudflare DNS propagates (1-5 min):${NC}"
echo "  - https://wa.bytenex.io (Evolution API)"
echo "  - https://n8n.bytenex.io (n8n)"
echo ""
echo -e "${GREEN}Cloudflare handles SSL/TLS automatically!${NC}"
echo ""

