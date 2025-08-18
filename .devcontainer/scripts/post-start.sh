#!/bin/bash
set -e

# Ensure PATH includes standard locations
export PATH="/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin:/usr/local/go/bin:/go/bin:$PATH"

echo "🔄 Running post-start setup..."

# Source terraform aliases if they exist
if [ -f "/workspace/.devcontainer/scripts/terraform-aliases.sh" ]; then
    source /workspace/.devcontainer/scripts/terraform-aliases.sh
fi

# Fix Git availability for VS Code
if [ -f /workspace/.devcontainer/scripts/fix-git.sh ]; then
    /bin/bash /workspace/.devcontainer/scripts/fix-git.sh
fi

# Ensure git safe directories are configured (prevents ownership check errors on Windows)
git config --global --add safe.directory '*' 2>/dev/null || true
git config --global core.autocrlf input 2>/dev/null || true

# Fix permissions for vscode user home directory
if [ -d "/home/vscode" ]; then
    sudo chown -R vscode:vscode /home/vscode 2>/dev/null || true
    sudo chmod 755 /home/vscode 2>/dev/null || true
fi

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

print_status() {
    echo -e "${GREEN}✓${NC} $1"
}

print_info() {
    echo -e "${YELLOW}ℹ${NC} $1"
}

# Check if Terraform binary exists and is working
if [ -f "/workspace/.artifacts/bin/terraform" ]; then
    print_info "Terraform version:"
    /workspace/.artifacts/bin/terraform version
else
    print_info "Terraform binary not found. Run 'tfbuild' to build it."
fi

# Check Go version
print_info "Go version:"
go version

# Check for any pending Go module updates
if [ -f "/workspace/terraform/go.mod" ]; then
    cd /workspace/terraform
    outdated=$(go list -u -m all 2>/dev/null | grep '\[' | head -5)
    if [ ! -z "$outdated" ]; then
        print_info "Some Go modules have updates available (showing first 5):"
        echo "$outdated"
    fi
fi

# Display workspace status
print_info "Workspace status:"
echo "  Terraform source: /workspace/terraform"
echo "  Working directory: /workspace"
echo "  Go modules: /go/pkg/mod"
echo "  Logs directory: /workspace/logs"

# Start Claude Agent if not running
if ! pgrep -f "node.*claude-agent" > /dev/null; then
    print_info "Starting Claude Agent..."
    start-claude-agent
else
    print_status "Claude Agent is already running"
fi

# Check Claude Agent health
if curl -s http://localhost:3000/health > /dev/null 2>&1; then
    print_status "Claude Agent is healthy on port 3000"
else
    print_info "Claude Agent may not be responding properly"
fi

# Check Git status if in a repo
if [ -d "/workspace/terraform/.git" ]; then
    cd /workspace/terraform
    branch=$(git branch --show-current 2>/dev/null || echo "detached")
    print_info "Git branch: $branch"
    
    # Check for uncommitted changes
    if [ -n "$(git status --porcelain 2>/dev/null)" ]; then
        print_info "You have uncommitted changes in the Terraform repository"
    fi
fi

# Display any existing CLAUDE.md if present
if [ -f "/workspace/terraform/CLAUDE.md" ]; then
    print_status "CLAUDE.md found - AI assistance file is available"
fi

# Show tips
echo ""
echo "💡 Quick tips:"
echo "  • Run 'tfhelp' to see available commands"
echo "  • Use 'tfbuild' to rebuild Terraform"
echo "  • Use 'tftest' to run tests"
echo "  • Press F5 in VS Code to start debugging"
echo ""

# Check if any background services are needed
if [ -f "/workspace/.env" ]; then
    source /workspace/.env
    if [ "$ENABLE_LOCALSTACK" = "true" ]; then
        print_info "LocalStack can be started with: docker-compose --profile aws-testing up -d localstack"
    fi
fi

print_status "Post-start setup completed!"