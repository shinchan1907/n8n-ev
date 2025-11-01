#!/bin/bash

# Deployment script - Start all services
# Run this after configuration is complete

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${GREEN}==================================================${NC}"
echo -e "${GREEN}Deploying Evolution API + n8n Services${NC}"
echo -e "${GREEN}==================================================${NC}"
echo ""

# Check if .env file exists
if [ ! -f ".env" ]; then
    echo -e "${RED}Error: .env file not found!${NC}"
    echo -e "${YELLOW}Please run: cp env.example .env${NC}"
    echo -e "${YELLOW}Then edit .env with your configuration${NC}"
    exit 1
fi

# Check if docker-compose is available
if ! command -v docker-compose &> /dev/null; then
    echo -e "${RED}Error: docker-compose not found!${NC}"
    echo -e "${YELLOW}Please run init.sh first${NC}"
    exit 1
fi

echo -e "${YELLOW}Step 1: Pulling latest Docker images...${NC}"
docker-compose pull

echo -e "${YELLOW}Step 2: Starting services...${NC}"
docker-compose up -d

echo -e "${YELLOW}Step 3: Waiting for services to initialize...${NC}"
sleep 10

echo -e "${YELLOW}Step 4: Checking service health...${NC}"
docker-compose ps

echo ""
echo -e "${GREEN}==================================================${NC}"
echo -e "${GREEN}Deployment Complete!${NC}"
echo -e "${GREEN}==================================================${NC}"
echo ""
echo -e "${BLUE}Service Status:${NC}"
docker-compose ps --format table
echo ""
echo -e "${BLUE}Access your services:${NC}"
echo "  - Evolution API: https://wa.bytenex.io"
echo "  - n8n: https://n8n.bytenex.io"
echo ""
echo -e "${BLUE}Useful commands:${NC}"
echo "  - View logs: docker-compose logs -f"
echo "  - Stop services: docker-compose down"
echo "  - Restart: docker-compose restart"
echo "  - Update: docker-compose pull && docker-compose up -d"
echo ""

