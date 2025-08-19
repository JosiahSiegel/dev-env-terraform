#!/bin/bash
# Setup MCP servers for new developers
# This script installs dependencies for the project's MCP servers

set -e

echo "Setting up MCP servers for Terraform DevContainer..."

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

# Check if Node.js is installed
if ! command -v node &> /dev/null; then
    echo -e "${YELLOW}Node.js is required but not installed.${NC}"
    echo "Please install Node.js from https://nodejs.org/"
    exit 1
fi

echo "Node.js version: $(node --version)"

# Install dependencies for devcontainer-bridge
echo -e "${YELLOW}Installing devcontainer-bridge dependencies...${NC}"
cd mcp-devcontainer-bridge
npm install --silent
echo -e "${GREEN}✓ devcontainer-bridge ready${NC}"

# Install dependencies for terraform-helper
echo -e "${YELLOW}Installing terraform-helper dependencies...${NC}"
cd ../.devcontainer/mcp-servers
npm install --silent
echo -e "${GREEN}✓ terraform-helper ready${NC}"

echo ""
echo -e "${GREEN}MCP servers setup complete!${NC}"
echo ""
echo "The following MCP servers are now available in this project:"
echo "  • devcontainer-bridge - Container control and Terraform tools"
echo "  • terraform-helper - Terraform development utilities"
echo ""
echo "These will load automatically when you open this project in Claude Code."
echo ""
echo "Next steps:"
echo "  1. Start the DevContainer: docker compose -f .devcontainer/docker-compose.yml up -d"
echo "  2. Open this project in Claude Code"
echo "  3. The MCP servers will be available automatically"