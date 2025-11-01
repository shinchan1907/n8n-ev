#!/bin/bash

# Backup script for Evolution API and n8n data
# Creates timestamped backups of all databases and volumes

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

BACKUP_DIR="./backups"
TIMESTAMP=$(date +%Y%m%d_%H%M%S)

echo -e "${GREEN}==================================================${NC}"
echo -e "${GREEN}Creating Backup${NC}"
echo -e "${GREEN}==================================================${NC}"
echo ""

# Create backup directory
mkdir -p "$BACKUP_DIR/$TIMESTAMP"

# Check if containers are running
if ! docker-compose ps | grep -q "evolution-postgres.*Up"; then
    echo -e "${RED}Warning: Evolution API database not running${NC}"
else
    echo -e "${YELLOW}Backing up Evolution API database...${NC}"
    docker exec evolution-postgres pg_dump -U evolution evolution > "$BACKUP_DIR/$TIMESTAMP/evolution-db.sql"
    echo -e "${GREEN}✓ Evolution API database backed up${NC}"
fi

if ! docker-compose ps | grep -q "n8n-postgres.*Up"; then
    echo -e "${RED}Warning: n8n database not running${NC}"
else
    echo -e "${YELLOW}Backing up n8n database...${NC}"
    docker exec n8n-postgres pg_dump -U n8n n8n > "$BACKUP_DIR/$TIMESTAMP/n8n-db.sql"
    echo -e "${GREEN}✓ n8n database backed up${NC}"
fi

# Backup configuration files
echo -e "${YELLOW}Backing up configuration files...${NC}"
if [ -f ".env" ]; then
    cp .env "$BACKUP_DIR/$TIMESTAMP/.env"
fi
if [ -f "docker-compose.yml" ]; then
    cp docker-compose.yml "$BACKUP_DIR/$TIMESTAMP/docker-compose.yml"
fi
echo -e "${GREEN}✓ Configuration files backed up${NC}"

# Compress backup
echo -e "${YELLOW}Compressing backup...${NC}"
cd "$BACKUP_DIR"
tar -czf "backup_$TIMESTAMP.tar.gz" "$TIMESTAMP"
rm -rf "$TIMESTAMP"
cd ..

# Get backup size
BACKUP_SIZE=$(du -h "$BACKUP_DIR/backup_$TIMESTAMP.tar.gz" | cut -f1)

echo ""
echo -e "${GREEN}==================================================${NC}"
echo -e "${GREEN}Backup Complete!${NC}"
echo -e "${GREEN}==================================================${NC}"
echo ""
echo -e "${BLUE}Backup location:${NC} $BACKUP_DIR/backup_$TIMESTAMP.tar.gz"
echo -e "${BLUE}Backup size:${NC} $BACKUP_SIZE"
echo ""

# Cleanup old backups (keep last 7 days)
echo -e "${YELLOW}Cleaning up old backups (keeping last 7 days)...${NC}"
find "$BACKUP_DIR" -name "backup_*.tar.gz" -mtime +7 -delete
echo -e "${GREEN}✓ Old backups cleaned${NC}"
echo ""

