#!/bin/bash
# Claude Code setup script for devcontainer

set -e

echo "🤖 Setting up Claude Code integration for devcontainer..."

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

print_status() {
    echo -e "${GREEN}✓${NC} $1"
}

print_info() {
    echo -e "${YELLOW}ℹ${NC} $1"
}

print_error() {
    echo -e "${RED}✗${NC} $1"
}

# Create necessary directories for Claude Code
print_info "Creating Claude Code directories..."
# Skip creating .claude directory as it's mounted read-only from host
if [ ! -d "/home/vscode/.claude" ]; then
    mkdir -p /home/vscode/.claude 2>/dev/null || print_info ".claude directory is read-only (mounted from host)"
fi
# Skip creating .local/share/claude-code as it's mounted read-only from host
if [ ! -d "/home/vscode/.local/share/claude-code" ]; then
    mkdir -p /home/vscode/.local/share/claude-code 2>/dev/null || print_info "claude-code directory is read-only (mounted from host)"
fi
mkdir -p /workspace/.claude/commands 2>/dev/null || true

# Set up additional working directories for Claude Code
print_info "Configuring additional working directories..."
# Only write settings if the directory is writable
if [ -w "/home/vscode/.claude" ]; then
    cat > /home/vscode/.claude/settings.json << 'EOF'
{
  "additionalDirectories": [
    "/workspace/terraform",
    "/mnt/c/repos",
    "/mnt/d"
  ],
  "permissions": {
    "allow": [
      "Read",
      "Grep",
      "Glob",
      "LS",
      "Bash(git status:*)",
      "Bash(git diff:*)",
      "Bash(git log:*)",
      "Bash(go build:*)",
      "Bash(go test:*)",
      "Bash(make:*)"
    ],
    "ask": [
      "Edit",
      "Write",
      "MultiEdit",
      "Bash(git push:*)",
      "Bash(git commit:*)"
    ],
    "deny": [
      "Read(./.env)",
      "Read(./.env.*)",
      "Read(./secrets/**)",
      "Read(./config/credentials.json)",
      "WebFetch",
      "Bash(rm -rf:*)"
    ]
  },
  "defaultMode": "acceptEdits",
  "disableBypassPermissionsMode": false
}
EOF
else
    print_info "Claude settings are read-only (using host configuration)"
fi

# Create CLAUDE.md file for the devcontainer environment
print_info "Creating CLAUDE.md for devcontainer context..."
cat > /workspace/CLAUDE.md << 'EOF'
# CLAUDE.md - DevContainer Environment

This is a Terraform development environment running in a Docker container.

## Environment Details

- **Container OS**: Ubuntu Linux
- **Go Version**: 1.24.5
- **Terraform Source**: /workspace/terraform
- **Host Drives**: Mounted at /mnt/c and /mnt/d (read-only)
- **Working Directory**: /workspace

## Available Tools

- Go compiler and tools
- Terraform (built from source)
- Protocol Buffer compiler (protoc)
- Cloud CLIs: AWS, Azure, GCP
- HashiCorp tools: Vault, Consul, Packer, Nomad
- Docker (via Docker-in-Docker)

## Development Commands

### Build Commands
- `tfbuild` - Build Terraform from source
- `make generate` - Generate Go code
- `make protobuf` - Generate protobuf files
- `make fmtcheck` - Check formatting
- `make vetcheck` - Run go vet
- `make staticcheck` - Run static analysis

### Test Commands
- `go test ./...` - Run all tests
- `go test -run TestName ./...` - Run specific test
- `TF_ACC=1 go test ./...` - Run acceptance tests
- `test-unit` - Run unit tests with race detection
- `test-acc` - Run acceptance tests

### Debugging
- VS Code debugger is configured with launch.json
- Use F5 to start debugging
- Multiple debug configurations available

## File Access

Claude Code has access to:
- `/workspace` - Main workspace directory
- `/workspace/terraform` - Terraform source code
- `/mnt/c` - Windows C: drive (read-only)
- `/mnt/d` - Windows D: drive (read-only)

## Security Notes

- Sensitive files (.env, secrets) are blocked by default
- Destructive commands require confirmation
- Host drives are mounted read-only for safety

## Testing Services

Optional services can be started with Docker Compose:
- LocalStack: `--profile aws-testing`
- Azurite: `--profile azure-testing`
- PostgreSQL/Consul: `--profile backend-testing`
- MinIO: `--profile storage-testing`
EOF

# Create helper script for Claude Code usage
print_info "Creating Claude Code helper script..."
sudo tee /usr/local/bin/claude-in-container > /dev/null << 'EOF'
#!/bin/bash
# Helper script to run Claude Code with devcontainer settings

# Check if we're in a container
if [ ! -f /.dockerenv ]; then
    echo "Error: This script should be run inside the devcontainer"
    exit 1
fi

# Set working directories
export CLAUDE_CODE_ADDITIONAL_DIRS="/workspace/terraform,/mnt/c/repos,/mnt/d"

# Run Claude Code with appropriate permissions
echo "Starting Claude Code with devcontainer configuration..."
echo "Working directories: /workspace, /workspace/terraform, /mnt/c, /mnt/d"
echo ""

# If Claude Code is installed on the host and accessible via network
if command -v claude &> /dev/null; then
    claude --add-dir /workspace/terraform --add-dir /mnt/c --add-dir /mnt/d "$@"
else
    echo "Claude Code is not installed in the container."
    echo "Please use Claude Code from your host machine with the following directories:"
    echo "  - Primary: $(pwd)"
    echo "  - Additional: /workspace/terraform, /mnt/c, /mnt/d"
fi
EOF

sudo chmod +x /usr/local/bin/claude-in-container

# Create MCP configuration file for project
print_info "Creating MCP configuration..."
cat > /workspace/.mcp.json << 'EOF'
{
  "mcpServers": {
    "terraform-helper": {
      "command": "node",
      "args": ["/workspace/.devcontainer/mcp-servers/terraform-helper.js"],
      "env": {
        "TERRAFORM_PATH": "/workspace/terraform",
        "TERRAFORM_BIN": "/workspace/.artifacts/bin/terraform"
      }
    }
  }
}
EOF

# Create a simple MCP server for Terraform operations
mkdir -p /workspace/.devcontainer/mcp-servers
cat > /workspace/.devcontainer/mcp-servers/terraform-helper.js << 'EOF'
// Simple MCP server for Terraform development tasks
const { spawn } = require('child_process');

// This is a placeholder for a custom MCP server
// You can extend this to provide Terraform-specific tools to Claude Code
console.log("Terraform MCP Helper Server - Ready");
EOF

# Set up environment variables for Claude Code
print_info "Setting up environment variables..."
cat >> /home/vscode/.bashrc << 'EOF'

# Claude Code Integration
export CLAUDE_CODE_WORKSPACE=/workspace
export CLAUDE_CODE_TERRAFORM_SOURCE=/workspace/terraform
export CLAUDE_CODE_HOST_C=/mnt/c
export CLAUDE_CODE_HOST_D=/mnt/d

# Function to connect Claude Code from host
claude-connect() {
    echo "To use Claude Code with this devcontainer from your host:"
    echo ""
    echo "1. Ensure the devcontainer is running"
    echo "2. From your host terminal, run:"
    echo "   claude --add-dir C:/repos/dev-env-terraform --add-dir C:/repos/terraform"
    echo ""
    echo "3. Claude Code will have access to:"
    echo "   - Your Terraform source code"
    echo "   - The devcontainer environment"
    echo "   - Your host drives (read-only)"
    echo ""
    echo "4. Use these paths in Claude Code:"
    echo "   - Container paths: /workspace/terraform"
    echo "   - Host paths: C:/repos/terraform"
}

# Alias to show Claude Code status
claude-status() {
    echo "Claude Code DevContainer Status:"
    echo "================================"
    echo "Workspace: /workspace"
    echo "Terraform Source: /workspace/terraform"
    echo "Host C: Drive: /mnt/c (read-only)"
    echo "Host D: Drive: /mnt/d (read-only)"
    echo ""
    if [ -f /workspace/.artifacts/bin/terraform ]; then
        echo "✓ Terraform binary is built"
    else
        echo "✗ Terraform binary not found (run 'tfbuild')"
    fi
    echo ""
    echo "Run 'claude-connect' for connection instructions"
}
EOF

# Create VS Code workspace settings for Claude Code
print_info "Configuring VS Code for Claude Code..."
mkdir -p /workspace/.vscode
cat > /workspace/.vscode/settings.json << 'EOF'
{
  "claude.workspaceFolders": [
    "/workspace",
    "/workspace/terraform",
    "/mnt/c",
    "/mnt/d"
  ],
  "claude.additionalContext": {
    "terraformSource": "/workspace/terraform",
    "devcontainerConfig": "/workspace/.devcontainer",
    "hostDrives": "/mnt/c, /mnt/d"
  },
  "terminal.integrated.env.linux": {
    "CLAUDE_CODE_WORKSPACE": "/workspace",
    "CLAUDE_CODE_TERRAFORM": "/workspace/terraform"
  }
}
EOF

print_status "Claude Code integration setup complete!"
echo ""
print_info "Quick Start:"
echo "  1. From host: Use Claude Code with paths C:/repos/terraform"
echo "  2. In container: Run 'claude-status' to check setup"
echo "  3. In container: Run 'claude-connect' for connection help"
echo ""
print_info "Claude Code can now access:"
echo "  • Terraform source: /workspace/terraform"
echo "  • Host C: drive: /mnt/c (read-only)"
echo "  • Host D: drive: /mnt/d (read-only)"
echo "  • DevContainer workspace: /workspace"