#!/bin/bash
# Claude MCP DevContainer Bridge installer for Linux/Mac
# Installs the MCP bridge to enable Claude Code to control the DevContainer
# The bridge connects to the Claude Agent running on ports 3000 (HTTP) and 3002 (WebSocket)

set -e

echo "🤖 Installing Claude DevContainer Bridge..."

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# Check if Node.js is installed
if ! command -v node &> /dev/null; then
    echo -e "${RED}✗ Node.js not found. Please install Node.js first.${NC}"
    echo -e "${YELLOW}  Install via: https://nodejs.org/ or your package manager${NC}"
    exit 1
fi

NODE_VERSION=$(node --version)
echo -e "${GREEN}✓ Node.js found: $NODE_VERSION${NC}"

# Determine MCP directory based on OS
if [[ "$OSTYPE" == "darwin"* ]]; then
    # macOS
    MCP_DIR="$HOME/Library/Application Support/claude-mcp"
else
    # Linux
    MCP_DIR="$HOME/.config/claude-mcp"
fi

# Create MCP directory if it doesn't exist
if [ ! -d "$MCP_DIR" ]; then
    echo -e "${YELLOW}Creating MCP directory...${NC}"
    mkdir -p "$MCP_DIR"
fi

# Copy bridge files
BRIDGE_DIR="$MCP_DIR/devcontainer-bridge"
echo -e "${YELLOW}Installing bridge to $BRIDGE_DIR...${NC}"

if [ -d "$BRIDGE_DIR" ]; then
    echo -e "${YELLOW}Removing existing installation...${NC}"
    rm -rf "$BRIDGE_DIR"
fi

# Copy files
cp -r ./mcp-devcontainer-bridge "$BRIDGE_DIR"

# Install dependencies
echo -e "${YELLOW}Installing dependencies...${NC}"
cd "$BRIDGE_DIR"
npm install --production
cd - > /dev/null
echo -e "${GREEN}✓ Dependencies installed${NC}"

# Update MCP configuration
CONFIG_FILE="$MCP_DIR/claude_config.json"

if [ -f "$CONFIG_FILE" ]; then
    echo -e "${YELLOW}Updating existing MCP configuration...${NC}"
    # Backup existing config
    cp "$CONFIG_FILE" "$CONFIG_FILE.bak"
    
    # Update config using jq if available, otherwise use node
    if command -v jq &> /dev/null; then
        jq '.mcpServers["devcontainer-bridge"] = {
            "command": "node",
            "args": ["'"$BRIDGE_DIR/index.js"'"],
            "env": {
                "CONTAINER_API": "http://localhost:3000"
            }
        }' "$CONFIG_FILE" > "$CONFIG_FILE.tmp" && mv "$CONFIG_FILE.tmp" "$CONFIG_FILE"
    else
        node -e "
        const fs = require('fs');
        const config = JSON.parse(fs.readFileSync('$CONFIG_FILE', 'utf8'));
        config.mcpServers = config.mcpServers || {};
        config.mcpServers['devcontainer-bridge'] = {
            command: 'node',
            args: ['$BRIDGE_DIR/index.js'],
            env: {
                CONTAINER_API: 'http://localhost:3000'
            }
        };
        fs.writeFileSync('$CONFIG_FILE', JSON.stringify(config, null, 2));
        "
    fi
else
    echo -e "${YELLOW}Creating new MCP configuration...${NC}"
    cat > "$CONFIG_FILE" << EOF
{
  "mcpServers": {
    "devcontainer-bridge": {
      "command": "node",
      "args": ["$BRIDGE_DIR/index.js"],
      "env": {
        "CONTAINER_API": "http://localhost:3000"
      }
    }
  }
}
EOF
fi

echo -e "${GREEN}✓ MCP configuration updated${NC}"

# Verify installation
echo -e "\n${CYAN}📋 Installation Summary:${NC}"
echo -e "  Bridge installed to: $BRIDGE_DIR"
echo -e "  Configuration saved to: $CONFIG_FILE"

echo -e "\n${CYAN}🚀 Next Steps:${NC}"
echo -e "  1. Start the DevContainer"
echo -e "  2. Restart Claude Code"
echo -e "  3. The 'devcontainer-bridge' MCP server will be available"

echo -e "\n${GREEN}✅ Installation complete!${NC}"