#!/bin/bash
set -e

# Ensure PATH includes standard locations
export PATH="/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin:/usr/local/go/bin:/go/bin:$PATH"

echo "🚀 Running post-create setup for Terraform development environment..."

# Fix Go directory permissions if needed (for mounted volumes)
if [ ! -w "/go/cache" ] || [ ! -w "/go/pkg/mod" ]; then
    echo "Fixing Go directory permissions..."
    sudo chown -R vscode:vscode /go 2>/dev/null || true
    sudo chmod -R 755 /go 2>/dev/null || true
fi

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${GREEN}✓${NC} $1"
}

print_error() {
    echo -e "${RED}✗${NC} $1"
}

print_info() {
    echo -e "${YELLOW}ℹ${NC} $1"
}

# Set up workspace structure following industry best practices
print_info "Setting up workspace structure..."

# Create essential workspace directories with proper permissions
for dir in /workspace/.local /workspace/.artifacts /workspace/.artifacts/bin /workspace/.tasks /workspace/logs /workspace/.cache /workspace/.config; do
    if [ ! -d "$dir" ]; then
        sudo mkdir -p "$dir"
        sudo chown -R vscode:vscode "$dir"
        sudo chmod -R 755 "$dir"
    fi
done

# Create Go configuration directory for user
if [ ! -d "/home/vscode/.config/go" ]; then
    mkdir -p /home/vscode/.config/go
    chown -R vscode:vscode /home/vscode/.config
    chmod -R 755 /home/vscode/.config
fi

# Copy workspace gitignore to reduce VS Code file tracking noise
if [ -f "/workspace/.devcontainer/workspace.gitignore" ] && [ ! -f "/workspace/.gitignore" ]; then
    cp /workspace/.devcontainer/workspace.gitignore /workspace/.gitignore
    print_info "Set up workspace .gitignore to reduce file tracking"
fi

# Ensure .cache subdirectories exist with proper permissions
for subdir in /workspace/.cache/go-build /workspace/.cache/go-generate; do
    if [ ! -d "$subdir" ]; then
        sudo mkdir -p "$subdir"
        sudo chown -R vscode:vscode "$subdir"
        sudo chmod -R 755 "$subdir"
    fi
done

# Run additional workspace setup if it exists
if [ -f "/workspace/.devcontainer/workspace-setup.sh" ]; then
    /bin/bash /workspace/.devcontainer/workspace-setup.sh
fi

print_status "Workspace structure configured"

# Set up Git configuration for the fork
print_info "Configuring Git..."
if [ ! -f ~/.gitconfig ]; then
    git config --global user.name "${GIT_USER_NAME:-Developer}"
    git config --global user.email "${GIT_USER_EMAIL:-developer@example.com}"
    git config --global init.defaultBranch main
    git config --global pull.rebase false
    git config --global core.editor "code --wait"
    print_status "Git configured"
else
    print_status "Git configuration already exists"
fi

# Add safe directories for mounted repositories
git config --global --add safe.directory /workspace/terraform
git config --global --add safe.directory /workspace
git config --global --add safe.directory /workspace/dev-env-terraform
print_status "Added safe directory exceptions for mounted repositories"

# Set up remote for the fork if in terraform directory
if [ -d "/workspace/terraform/.git" ]; then
    cd /workspace/terraform
    # Check if upstream remote exists
    if ! git remote | grep -q "^upstream$"; then
        git remote add upstream https://github.com/hashicorp/terraform.git
        print_status "Added upstream remote for HashiCorp Terraform"
    fi
    # Check if origin points to fork
    if git remote get-url origin | grep -q "hashicorp/terraform"; then
        print_info "Updating origin to point to fork..."
        git remote set-url origin https://github.com/JosiahSiegel/terraform.git
        print_status "Set origin to fork repository"
    fi
fi

# Build Terraform if source is available
if [ -d "/workspace/terraform" ] && [ -f "/workspace/terraform/go.mod" ]; then
    print_info "Building Terraform from source..."
    cd /workspace/terraform
    
    # Check if we need to build
    if [ ! -f "/workspace/.artifacts/bin/terraform" ]; then
        # Build Terraform using task runner
        if [ -f "/workspace/.local/task-runner.sh" ]; then
            if /workspace/.local/task-runner.sh build; then
                print_status "Terraform built successfully"
                if [ -f "/workspace/.artifacts/bin/terraform" ]; then
                    /workspace/.artifacts/bin/terraform version
                fi
            else
                print_error "Failed to build Terraform (this is expected on first setup)"
                print_info "You can build Terraform later using: tfbuild or task build"
            fi
        else
            # Fallback to direct build
            if go build -o /workspace/.artifacts/bin/terraform .; then
                print_status "Terraform built successfully"
                /workspace/.artifacts/bin/terraform version
            else
                print_error "Failed to build Terraform (this is expected on first setup)"
                print_info "You can build Terraform later using: tfbuild or go build"
            fi
        fi
    else
        print_status "Terraform binary already exists"
        /workspace/.artifacts/bin/terraform version || true
    fi
    
    # Set up Go build cache for better performance
    export GOCACHE="/workspace/.cache/go-build"
    export GOMODCACHE="/go/pkg/mod"
    GENERATED_CACHE="/workspace/.cache/go-generate"
    
    # Generate any required files with advanced optimizations
    if [ -f "Makefile" ]; then
        print_info "Running optimized make generate (this may take a few minutes on first run)..."
        # Use the optimized generation script with Context7 research improvements
        if [ -f "/workspace/.devcontainer/scripts/optimize-go-generate.sh" ]; then
            # Use sudo for chmod if needed, or skip if already executable
            if [ ! -x "/workspace/.devcontainer/scripts/optimize-go-generate.sh" ]; then
                sudo chmod +x /workspace/.devcontainer/scripts/optimize-go-generate.sh 2>/dev/null || true
            fi
            # Try running with bash explicitly if direct execution fails
            bash /workspace/.devcontainer/scripts/optimize-go-generate.sh || \
                GOMAXPROCS=4 GOCACHE=$GOCACHE GOMODCACHE=$GOMODCACHE make generate 2>/dev/null || \
                print_info "Make generate completed with warnings"
        else
            # Fallback to basic optimization if script not available
            GOMAXPROCS=4 GOCACHE=$GOCACHE GOMODCACHE=$GOMODCACHE make generate 2>/dev/null || print_info "Make generate completed with warnings"
        fi
    fi
fi

# Install pre-commit hooks if .pre-commit-config.yaml exists
if [ -f "/workspace/.pre-commit-config.yaml" ]; then
    print_info "Installing pre-commit hooks..."
    pip install --user pre-commit
    pre-commit install
    print_status "Pre-commit hooks installed"
fi

# Set up Go workspace
print_info "Setting up Go workspace..."
go env -w GOPATH=/go
go env -w GO111MODULE=on
go env -w GOPROXY=https://proxy.golang.org,direct
go env -w GOSUMDB=sum.golang.org

# Download Go module dependencies if go.mod exists
if [ -f "/workspace/terraform/go.mod" ]; then
    print_info "Downloading Go module dependencies..."
    cd /workspace/terraform
    go mod download
    print_status "Go modules downloaded"
fi

# Install additional Go tools for development
print_info "Installing additional Go development tools..."
go install github.com/hashicorp/terraform-plugin-docs/cmd/tfplugindocs@latest 2>/dev/null || true
go install github.com/hashicorp/terraform-plugin-sdk/v2/cmd/tf-sdk-migrator@latest 2>/dev/null || true

# Create helpful aliases
print_info "Setting up shell aliases..."

# Source the terraform aliases
if [ -f "/workspace/.devcontainer/scripts/terraform-aliases.sh" ]; then
    echo "source /workspace/.devcontainer/scripts/terraform-aliases.sh" >> ~/.bashrc
fi

# Add additional aliases
cat >> ~/.bashrc << 'EOF'

# Git aliases
alias gs='git status'
alias gd='git diff'
alias gc='git commit'
alias gp='git push'
alias gl='git log --oneline --graph --decorate'

# Workspace tools (industry standard)
alias workflow='/workspace/.local/dev-workflow.sh'
alias task='/workspace/.local/task-runner.sh'
alias workspace-info='echo "Workspace: /workspace"; echo "Target repo: /workspace/terraform"; echo "Artifacts: /workspace/.artifacts"; echo "Task cache: /workspace/.tasks"'

# Utility functions
tfplan() {
    tf plan -out=tfplan && tf show -json tfplan | jq '.'
}

tfwatch() {
    while true; do
        clear
        echo "Watching for changes..."
        tf plan
        inotifywait -q -e modify,create,delete -r .
    done
}

# Show Terraform development tips
tfhelp() {
    echo "Terraform Development Commands:"
    echo "  tfbuild    - Build Terraform from source (cached)"
    echo "  tfcheck    - Run format and vet checks"
    echo "  tftest     - Run tests"
    echo "  tfdev      - Run Terraform with debug logging"
    echo "  test-unit  - Run unit tests with race detection"
    echo "  test-acc   - Run acceptance tests"
    echo ""
    echo "Workspace Tools (Industry Standard):"
    echo "  workflow   - Interactive workflow manager"
    echo "  task       - Task runner with caching"
    echo "  workspace-info - Show workspace structure"
    echo ""
    echo "Makefile targets:"
    echo "  make generate    - Generate code"
    echo "  make protobuf    - Generate protobuf files"
    echo "  make fmtcheck    - Check Go formatting"
    echo "  make vetcheck    - Run go vet"
    echo "  make staticcheck - Run static analysis"
}
EOF

# Source the updated bashrc
source ~/.bashrc

# Create a welcome message
cat > /workspace/.devcontainer/WELCOME.md << 'EOF'
# Welcome to Terraform Development Environment! 🚀

## Quick Start

### Build Terraform
```bash
tfbuild  # Uses task runner with caching
# or: task build
# or: /workspace/.local/task-runner.sh build
```

### Run Tests
```bash
# Unit tests
go test ./internal/terraform/...

# Single test
go test -run TestContextPlan ./internal/terraform

# Acceptance tests (requires cloud credentials)
TF_ACC=1 go test ./internal/cloud/e2e/...
```

### Code Quality
```bash
make fmtcheck      # Format check
make vetcheck      # Vet check  
make staticcheck   # Static analysis
```

### Development Workflow
1. Make changes to the code
2. Run `tfbuild` to rebuild
3. Test with `tf plan` or `tf apply`
4. Run relevant tests
5. Check code quality with `tfcheck`

### Debugging
- Use VS Code's built-in debugger (F5)
- Set `TF_LOG=DEBUG` for verbose output
- Use `tfdev` alias for debug-enabled Terraform

### Available Services (via Docker Compose profiles)
- LocalStack: `--profile aws-testing`
- Azurite: `--profile azure-testing`
- PostgreSQL & Consul: `--profile backend-testing`
- MinIO: `--profile storage-testing`

Type `tfhelp` for a list of helpful aliases and commands.
EOF

# Set up MCP configuration if mounted
if [ -d "/home/vscode/.config/claude-mcp" ]; then
    print_info "MCP configuration detected from host"
    # Since the directory is already mounted at the correct location, no symlink needed
    # The mount is read-only, so we can't create symlinks in that directory
    print_status "MCP configuration available at /home/vscode/.config/claude-mcp"
fi

# Set up Claude Code integration for host-based usage
if [ -f "/workspace/.devcontainer/claude-code-setup.sh" ]; then
    print_info "Setting up Claude Code integration for host-based usage..."
    /bin/bash /workspace/.devcontainer/claude-code-setup.sh
    print_status "Claude Code integration configured"
fi

# Check MCP Bridge installation status
# Note: Claude Agent now starts automatically via docker-compose on ports 3000 (HTTP) and 3002 (WebSocket)
if [ -f "/workspace/.devcontainer/scripts/auto-install-bridge.sh" ]; then
    print_info "Checking MCP Bridge installation..."
    # Don't try to chmod mounted files, just run with bash
    /bin/bash /workspace/.devcontainer/scripts/auto-install-bridge.sh
fi

# Set up Terraform subagents
if [ -f "/workspace/.devcontainer/scripts/subagent-loader.sh" ]; then
    print_info "Installing Terraform development subagents..."
    /bin/bash /workspace/.devcontainer/scripts/subagent-loader.sh
    print_status "Terraform subagents installed"
fi

# Set up contribution workflow
if [ -f "/workspace/.devcontainer/scripts/contribution-setup.sh" ]; then
    print_info "Setting up HashiCorp contribution workflow..."
    /bin/bash /workspace/.devcontainer/scripts/contribution-setup.sh
    print_status "Contribution workflow configured"
fi

print_status "Post-create setup completed successfully!"
print_info "Type 'tfhelp' for available commands and aliases"
print_info "Type 'claude-status' for Claude Code integration status"
echo ""
echo "Happy Terraform development! 🎉"