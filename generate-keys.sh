#!/bin/bash

# Generate random keys and passwords for .env file
# This script generates secure random keys for your services

set -e

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${GREEN}==================================================${NC}"
echo -e "${GREEN}Generating Secure Keys and Passwords${NC}"
echo -e "${GREEN}==================================================${NC}"
echo ""

# Function to generate random string
generate_random() {
    local length=${1:-32}
    openssl rand -hex $length 2>/dev/null || cat /dev/urandom | tr -dc 'a-zA-Z0-9' | fold -w $length | head -n 1
}

echo -e "${YELLOW}Generated secure keys:${NC}"
echo ""
echo "EVOLUTION_DB_PASSWORD=$(generate_random 32)"
echo "RABBITMQ_PASSWORD=$(generate_random 32)"
echo "EVOLUTION_API_KEY=$(generate_random 64)"
echo "N8N_DB_PASSWORD=$(generate_random 32)"
echo "N8N_AUTH_PASSWORD=$(generate_random 32)"
echo "N8N_ENCRYPTION_KEY=$(generate_random 32)"
echo ""

echo -e "${GREEN}Copy these values to your .env file${NC}"

