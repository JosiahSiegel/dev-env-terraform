#!/bin/bash
set -e

# Workspace Setup Script - Industry Standard Pattern
# This script sets up the workspace structure following best practices for
# development containers with clear separation between dev environment and target code

echo "🚀 Setting up workspace structure..."

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

print_status() {
    echo -e "${GREEN}✓${NC} $1"
}

print_info() {
    echo -e "${YELLOW}ℹ${NC} $1"
}

# Workspace structure following industry best practices:
# /workspace/
#   ├── .devcontainer/     # Development environment (from this repo)
#   ├── terraform/         # Target repository (fork)
#   ├── .tasks/           # Turborepo-style task cache
#   ├── .artifacts/       # Build artifacts
#   └── .local/           # Local development files

# Create workspace structure
print_info "Creating workspace directories..."
mkdir -p /workspace/.tasks
mkdir -p /workspace/.artifacts
mkdir -p /workspace/.local
mkdir -p /workspace/.local/cache
mkdir -p /workspace/.local/logs

# Set up symbolic links for easier access
if [ ! -L "/workspace/src" ] && [ -d "/workspace/terraform" ]; then
    ln -s /workspace/terraform /workspace/src
    print_status "Created symbolic link: /workspace/src -> /workspace/terraform"
fi

# Create workspace configuration file
cat > /workspace/.workspace.json << 'EOF'
{
  "version": "1.0.0",
  "workspace": {
    "root": "/workspace",
    "source": "/workspace/terraform",
    "devcontainer": "/workspace/.devcontainer",
    "cache": "/workspace/.tasks",
    "artifacts": "/workspace/.artifacts",
    "local": "/workspace/.local"
  },
  "repository": {
    "origin": "https://github.com/JosiahSiegel/terraform.git",
    "upstream": "https://github.com/hashicorp/terraform.git",
    "branch": "main"
  },
  "tasks": {
    "build": {
      "command": "go build -o bin/terraform .",
      "outputs": ["bin/terraform"],
      "cache": true
    },
    "test": {
      "command": "go test ./...",
      "dependsOn": ["build"],
      "cache": true
    },
    "dev": {
      "command": "go build -o bin/terraform . && ./bin/terraform",
      "persistent": true,
      "cache": false
    }
  }
}
EOF
print_status "Created workspace configuration"

# Create task runner script (Turborepo-inspired)
cat > /workspace/.local/task-runner.sh << 'EOF'
#!/bin/bash
# Task runner following Turborepo patterns

TASK=$1
WORKSPACE_CONFIG="/workspace/.workspace.json"

if [ -z "$TASK" ]; then
    echo "Usage: task-runner.sh <task-name>"
    echo "Available tasks:"
    jq -r '.tasks | keys[]' "$WORKSPACE_CONFIG" 2>/dev/null
    exit 1
fi

# Get task configuration
TASK_CMD=$(jq -r ".tasks.$TASK.command" "$WORKSPACE_CONFIG" 2>/dev/null)
TASK_CACHE=$(jq -r ".tasks.$TASK.cache" "$WORKSPACE_CONFIG" 2>/dev/null)
TASK_OUTPUTS=$(jq -r ".tasks.$TASK.outputs[]?" "$WORKSPACE_CONFIG" 2>/dev/null)

if [ "$TASK_CMD" = "null" ]; then
    echo "Task '$TASK' not found"
    exit 1
fi

# Create cache directory for this task
CACHE_DIR="/workspace/.tasks/$TASK"
mkdir -p "$CACHE_DIR"

# Check cache if enabled
if [ "$TASK_CACHE" = "true" ] && [ -f "$CACHE_DIR/.completed" ]; then
    echo "Using cached result for task: $TASK"
    exit 0
fi

# Run the task
echo "Running task: $TASK"
cd /workspace/terraform
eval "$TASK_CMD"

# Mark as completed if successful
if [ $? -eq 0 ] && [ "$TASK_CACHE" = "true" ]; then
    touch "$CACHE_DIR/.completed"
    echo "Task completed and cached: $TASK"
fi
EOF
chmod +x /workspace/.local/task-runner.sh
print_status "Created task runner"

# Create development workflow script
cat > /workspace/.local/dev-workflow.sh << 'EOF'
#!/bin/bash
# Development workflow following industry best practices

echo "🔄 Development Workflow Manager"
echo "=============================="

# Function to sync with upstream
sync_upstream() {
    cd /workspace/terraform
    echo "Fetching upstream changes..."
    git fetch upstream
    git checkout main
    git merge upstream/main
    echo "Synced with upstream"
}

# Function to create feature branch
create_feature() {
    FEATURE_NAME=$1
    if [ -z "$FEATURE_NAME" ]; then
        echo "Usage: create_feature <feature-name>"
        return 1
    fi
    cd /workspace/terraform
    git checkout -b "feature/$FEATURE_NAME"
    echo "Created feature branch: feature/$FEATURE_NAME"
}

# Function to prepare PR
prepare_pr() {
    cd /workspace/terraform
    echo "Running quality checks..."
    make fmtcheck
    make vetcheck
    make staticcheck
    echo "Running tests..."
    go test ./internal/terraform/...
    echo "Ready for PR submission"
}

# Interactive menu
echo "Select an action:"
echo "1) Sync with upstream"
echo "2) Create feature branch"
echo "3) Prepare for PR"
echo "4) Run development server"
echo "5) Run tests"

read -p "Choice: " choice

case $choice in
    1) sync_upstream ;;
    2) read -p "Feature name: " fname && create_feature "$fname" ;;
    3) prepare_pr ;;
    4) /workspace/.local/task-runner.sh dev ;;
    5) /workspace/.local/task-runner.sh test ;;
    *) echo "Invalid choice" ;;
esac
EOF
chmod +x /workspace/.local/dev-workflow.sh
print_status "Created development workflow manager"

# Create AI assistant context file
cat > /workspace/AI_CONTEXT.md << 'EOF'
# AI Assistant Context

## Workspace Structure
```
/workspace/
├── .devcontainer/       # Development environment configuration
├── terraform/          # Target repository (Terraform source)
├── .tasks/            # Task cache (Turborepo pattern)
├── .artifacts/        # Build outputs
├── .local/            # Local development tools
└── .workspace.json    # Workspace configuration
```

## Key Patterns

### 1. Separation of Concerns
- **Development Environment**: `/workspace/.devcontainer/`
- **Target Code**: `/workspace/terraform/`
- **Generated Files**: `/workspace/.artifacts/`

### 2. Task Management (Turborepo-inspired)
```bash
# Run tasks using the task runner
/workspace/.local/task-runner.sh build
/workspace/.local/task-runner.sh test
/workspace/.local/task-runner.sh dev
```

### 3. Git Workflow
- **Origin**: Your fork (JosiahSiegel/terraform)
- **Upstream**: Official repo (hashicorp/terraform)
- **Pattern**: Fork → Feature Branch → PR to Upstream

### 4. File References
When referencing files, use these patterns:
- Source code: `/workspace/terraform/internal/...`
- Build output: `/workspace/.artifacts/bin/terraform`
- Logs: `/workspace/.local/logs/...`

## Development Commands

### Quick Actions
```bash
tfbuild         # Build Terraform
tftest          # Run tests
tfcheck         # Run quality checks
dev-workflow    # Interactive workflow manager
task-runner     # Run defined tasks
```

### Direct Commands
```bash
cd /workspace/terraform
go build -o bin/terraform .
go test ./internal/terraform/...
make fmtcheck && make vetcheck
```

## Best Practices

1. **Always work in feature branches**
2. **Run quality checks before commits**
3. **Keep dev environment and target code separate**
4. **Use task caching for faster iterations**
5. **Reference files with full paths for clarity**
EOF
print_status "Created AI context documentation"

# Create helper aliases
cat >> ~/.bashrc << 'EOF'

# Workspace navigation
alias ws='cd /workspace'
alias src='cd /workspace/terraform'
alias dev='cd /workspace/.devcontainer'

# Task shortcuts
alias task='/workspace/.local/task-runner.sh'
alias workflow='/workspace/.local/dev-workflow.sh'

# Development helpers
tfwatch() {
    while true; do
        clear
        echo "Watching for changes..."
        /workspace/.local/task-runner.sh build
        inotifywait -q -e modify,create,delete -r /workspace/terraform/internal
    done
}

# Show workspace structure
workspace-info() {
    echo "Workspace Structure:"
    echo "==================="
    echo "Root:        /workspace"
    echo "Source:      /workspace/terraform"
    echo "DevContainer: /workspace/.devcontainer"
    echo "Artifacts:   /workspace/.artifacts"
    echo "Cache:       /workspace/.tasks"
    echo ""
    echo "Repository:"
    echo "==========="
    cd /workspace/terraform 2>/dev/null && git remote -v
}
EOF

print_status "Workspace setup completed!"
print_info "Run 'workspace-info' to see the workspace structure"
print_info "Run 'workflow' for interactive development workflow"
print_info "Run 'task <name>' to execute defined tasks"