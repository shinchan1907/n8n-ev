#!/bin/bash

# Update script for Evolution API and n8n services
# Pulls latest images and updates all containers

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${GREEN}==================================================${NC}"
echo -e "${GREEN}Updating Services${NC}"
echo -e "${GREEN}==================================================${NC}"
echo ""

# Check if docker-compose is available
if ! command -v docker-compose &> /dev/null; then
    echo -e "${RED}Error: docker-compose not found!${NC}"
    exit 1
fi

# Ask for confirmation
read -p "Do you want to backup before updating? (recommended) [y/N]: " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo -e "${YELLOW}Creating backup...${NC}"
    bash backup.sh
fi

echo -e "${YELLOW}Step 1: Pulling latest images...${NC}"
docker-compose pull

echo -e "${YELLOW}Step 2: Recreating containers with new images...${NC}"
docker-compose up -d --force-recreate

echo -e "${YELLOW}Step 3: Removing unused images...${NC}"
docker image prune -f

echo -e "${YELLOW}Step 4: Checking service health...${NC}"
sleep 10
docker-compose ps

echo ""
echo -e "${GREEN}==================================================${NC}"
echo -e "${GREEN}Update Complete!${NC}"
echo -e "${GREEN}==================================================${NC}"
echo ""
echo -e "${BLUE}Service Status:${NC}"
docker-compose ps --format table
echo ""
echo -e "${BLUE}Recent logs:${NC}"
docker-compose logs --tail=50
echo ""

