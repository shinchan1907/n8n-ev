#!/bin/bash

# Cloudflare DNS and SSL Setup Script
# This script helps configure Cloudflare DNS for your domains

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

echo -e "${GREEN}==================================================${NC}"
echo -e "${GREEN}Cloudflare DNS Configuration Helper${NC}"
echo -e "${GREEN}==================================================${NC}"
echo ""

# Get server IP
SERVER_IP=$(curl -s ifconfig.me 2>/dev/null || curl -s icanhazip.com 2>/dev/null || echo "Unable to detect")

echo -e "${BLUE}Your server IP: ${GREEN}$SERVER_IP${NC}"
echo ""
echo -e "${YELLOW}Follow these steps to configure Cloudflare DNS:${NC}"
echo ""
echo -e "${BLUE}1.${NC} Log in to your Cloudflare dashboard"
echo -e "${BLUE}2.${NC} Select the ${YELLOW}bytenex.io${NC} domain"
echo -e "${BLUE}3.${NC} Go to ${YELLOW}DNS > Records${NC}"
echo ""
echo -e "${BLUE}4.${NC} Add/Update these DNS records:"
echo ""
echo -e "   ${GREEN}Type${NC}    ${GREEN}Name${NC}    ${GREEN}Content${NC}              ${GREEN}Proxy${NC}    ${GREEN}TTL${NC}"
echo -e "   ${YELLOW}A${NC}        ${YELLOW}wa${NC}     ${YELLOW}$SERVER_IP${NC}     ${YELLOW}DNS only${NC}   ${YELLOW}300${NC}"
echo -e "   ${YELLOW}A${NC}        ${YELLOW}n8n${NC}    ${YELLOW}$SERVER_IP${NC}     ${YELLOW}DNS only${NC}   ${YELLOW}300${NC}"
echo ""
echo -e "${BLUE}5.${NC} Go to ${YELLOW}SSL/TLS${NC} settings:"
echo -e "   - Mode: ${GREEN}Full (strict)${NC} (recommended) or ${YELLOW}Flexible${NC}"
echo -e "   - Always Use HTTPS: ${GREEN}On${NC}"
echo -e "   - Automatic HTTPS Rewrites: ${GREEN}On${NC}"
echo ""
echo -e "${BLUE}6.${NC} Go to ${YELLOW}Speed${NC} settings:"
echo -e "   - Auto Minify: Enable ${GREEN}JS${NC}, ${GREEN}CSS${NC}, ${GREEN}HTML${NC} (optional)"
echo -e "   - Brotli: ${GREEN}On${NC}"
echo ""
echo -e "${BLUE}7.${NC} Go to ${YELLOW}Caching${NC} settings:"
echo -e "   - Caching Level: ${GREEN}Standard${NC}"
echo -e "   - Browser Cache TTL: ${GREEN}Respect Existing Headers${NC}"
echo ""
echo -e "${BLUE}8.${NC} Go to ${YELLOW}Network${NC} settings:"
echo -e "   - HTTP/2: ${GREEN}On${NC}"
echo -e "   - HTTP/3 (with QUIC): ${GREEN}On${NC}"
echo -e "   - 0-RTT Connection Resumption: ${GREEN}On${NC}"
echo ""
echo -e "${YELLOW}After configuring Cloudflare:${NC}"
echo ""
echo "   - Wait 1-5 minutes for DNS propagation"
echo "   - Your services will be available at:"
echo "     - https://wa.bytenex.io (Evolution API)"
echo "     - https://n8n.bytenex.io (n8n)"
echo ""
echo -e "${GREEN}Cloudflare handles SSL/TLS automatically!${NC}"
echo ""

