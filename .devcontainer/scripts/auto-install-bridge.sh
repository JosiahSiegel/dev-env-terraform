#!/bin/bash
# Automatic MCP Bridge checker - runs inside container to check host setup
# Note: Claude Agent starts automatically via docker-compose on ports 3000 (HTTP) and 3002 (WebSocket)

set -e

echo "🤖 Checking Claude MCP Bridge installation..."

# Check if Claude Agent is running (should be started automatically by docker-compose)
if ! pgrep -f "node.*claude-agent" > /dev/null; then
    echo "Claude Agent not detected. It should start automatically via docker-compose."
    echo "Attempting manual start as fallback..."
    if command -v start-claude-agent &> /dev/null; then
        start-claude-agent
    else
        mkdir -p /workspace/logs
        cd /opt/claude-agent && nohup node server.js > /workspace/logs/claude-agent.log 2>&1 &
        sleep 3
    fi
fi

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m'

# Function to detect OS
detect_os() {
    if [[ "$OSTYPE" == "msys" ]] || [[ "$OSTYPE" == "cygwin" ]] || [[ "$OSTYPE" == "win32" ]]; then
        echo "windows"
    elif [[ "$OSTYPE" == "darwin"* ]]; then
        echo "macos"
    else
        echo "linux"
    fi
}

# Function to find host MCP directory
find_mcp_dir() {
    local os_type=$1
    
    # Check if MCP dir is already mounted
    if [ -d "/home/vscode/.config/claude-mcp" ] && [ -f "/home/vscode/.config/claude-mcp/claude_config.json" ]; then
        echo "/home/vscode/.config/claude-mcp"
        return 0
    fi
    
    # Try to find it based on OS
    case $os_type in
        windows)
            # Check common Windows paths via mounted drives
            for path in "/mnt/c/Users/*/AppData/Roaming/claude-mcp" \
                       "/mnt/c/Users/*/AppData/Roaming/Claude/claude_config.json"; do
                if ls $path 2>/dev/null | head -1 > /dev/null; then
                    echo $(ls $path 2>/dev/null | head -1)
                    return 0
                fi
            done
            ;;
        macos)
            if [ -d "/mnt/Users/${USER}/Library/Application Support/claude-mcp" ]; then
                echo "/mnt/Users/${USER}/Library/Application Support/claude-mcp"
                return 0
            fi
            ;;
        linux)
            if [ -d "/home/vscode/.config/claude-mcp" ]; then
                echo "/home/vscode/.config/claude-mcp"
                return 0
            fi
            ;;
    esac
    
    return 1
}

# Detect OS
OS_TYPE=$(detect_os)
echo "Detected OS: $OS_TYPE"

# Find MCP directory
MCP_DIR=$(find_mcp_dir $OS_TYPE) || {
    echo -e "${YELLOW}⚠️ Could not find Claude MCP configuration directory${NC}"
    echo "The MCP bridge will need to be installed manually on your host."
    echo ""
    echo "To install manually, run on your host machine:"
    echo "  Windows: .\\scripts\\install-claude-bridge.ps1"
    echo "  Linux/Mac: ./scripts/install-claude-bridge.sh"
    exit 0
}

echo "Found MCP directory: $MCP_DIR"

# Check if bridge is already configured
if [ -f "$MCP_DIR/claude_config.json" ]; then
    if grep -q "devcontainer-bridge" "$MCP_DIR/claude_config.json" 2>/dev/null; then
        echo -e "${GREEN}✅ Claude MCP Bridge is already configured${NC}"
        
        # Check if agent is running
        if curl -s http://localhost:3000/health > /dev/null 2>&1; then
            echo -e "${GREEN}✅ Claude Agent is running${NC}"
        else
            echo -e "${YELLOW}⚠️ Claude Agent is not responding. Starting...${NC}"
            start-claude-agent
        fi
        
        exit 0
    fi
fi

echo -e "${CYAN}📦 Installing Claude MCP Bridge...${NC}"

# Create a marker file to indicate installation is needed
MARKER_FILE="/workspace/.devcontainer/.claude-bridge-needed"
touch $MARKER_FILE

# Create installation info file
cat > /workspace/.devcontainer/CLAUDE_BRIDGE_INSTALL.md << 'EOF'
# Claude MCP Bridge Installation Required

The DevContainer is ready, but the Claude MCP Bridge needs to be installed on your host machine for full integration.

**Note:** The Claude Agent now starts automatically on container startup (ports 3000 HTTP, 3002 WebSocket).

## Quick Install

### Windows (PowerShell or Git Bash):
```powershell
cd C:\repos\dev-env-terraform
.\scripts\install-claude-bridge.ps1
```

### Linux/macOS:
```bash
cd /path/to/dev-env-terraform
./scripts/install-claude-bridge.sh
```

## What This Enables

Once installed, Claude Code will have these tools available:
- `container_exec` - Execute any command in the container
- `terraform_build` - Build Terraform with options
- `terraform_test` - Run tests with patterns and options
- `container_status` - Check container and tools status
- `checkpoint_create` - Save development state
- `checkpoint_restore` - Restore to previous state

## After Installation

1. Restart Claude Code to load the new MCP server
2. The tools will be automatically available
3. You can verify with: "Use the container_status tool"
4. The Claude Agent is already running automatically in the container

## Manual Installation

If the automatic installer doesn't work, see: [docs/CLAUDE_BRIDGE_README.md](docs/CLAUDE_BRIDGE_README.md)
EOF

echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo -e "${YELLOW}📋 ACTION REQUIRED: Install Claude MCP Bridge on Host${NC}"
echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
echo ""
echo "The container is ready, but for full Claude integration, run ONE of these commands on your HOST machine:"
echo ""
echo -e "${CYAN}Windows (PowerShell):${NC}"
echo "  cd C:\\repos\\dev-env-terraform"
echo "  .\\scripts\\install-claude-bridge.ps1"
echo ""
echo -e "${CYAN}Linux/Mac (Terminal):${NC}"
echo "  cd $(pwd)"
echo "  ./scripts/install-claude-bridge.sh"
echo ""
echo -e "${YELLOW}After installation, restart Claude Code to enable the new tools.${NC}"
echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"

# Create a VS Code notification task
if [ -d "/workspace/.vscode" ]; then
    cat > /workspace/.vscode/install-bridge.code-workspace << 'EOF'
{
    "folders": [
        {
            "path": ".."
        }
    ],
    "settings": {
        "window.showStartupPrompt": true
    },
    "extensions": {
        "recommendations": [
            "ms-vscode-remote.remote-containers"
        ]
    },
    "launch": {
        "version": "0.2.0",
        "configurations": []
    },
    "tasks": {
        "version": "2.0.0",
        "tasks": [
            {
                "label": "Install Claude MCP Bridge (Windows)",
                "type": "shell",
                "command": "powershell",
                "args": [
                    "-ExecutionPolicy", "Bypass",
                    "-File", "${workspaceFolder}/scripts/install-claude-bridge.ps1"
                ],
                "windows": {
                    "command": "powershell",
                    "args": [
                        "-ExecutionPolicy", "Bypass",
                        "-File", "${workspaceFolder}\\scripts\\install-claude-bridge.ps1"
                    ]
                },
                "presentation": {
                    "reveal": "always",
                    "panel": "new"
                },
                "problemMatcher": []
            },
            {
                "label": "Install Claude MCP Bridge (Linux/Mac)",
                "type": "shell",
                "command": "bash",
                "args": [
                    "${workspaceFolder}/scripts/install-claude-bridge.sh"
                ],
                "presentation": {
                    "reveal": "always",
                    "panel": "new"
                },
                "problemMatcher": []
            }
        ]
    }
}
EOF
fi

echo ""
echo -e "${GREEN}✅ Container setup complete!${NC}"
echo -e "${YELLOW}📌 See CLAUDE_BRIDGE_INSTALL.md for installation instructions${NC}"