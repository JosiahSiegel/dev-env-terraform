# CLAUDE.md - Terraform Development Environment

This file provides comprehensive guidance to Claude Code when working with the Terraform development environment and contributing to the Terraform Core repository.

## Repository Context

This is a **development environment** for contributing to Terraform Core via:
- **Fork Repository**: https://github.com/JosiahSiegel/terraform
- **Upstream Repository**: https://github.com/hashicorp/terraform
- **Development Container**: Fully configured Go 1.24.5 environment with all Terraform development tools (matching upstream requirements)

## Workspace Organization (Industry Standard Pattern)

This development environment follows the **DevContainer + Target Repository** pattern, which is the industry standard for AI-assisted development and modern DevOps workflows.

### Workspace Structure
```
/workspace/
├── .devcontainer/       # Development environment (this repo)
│   ├── Dockerfile      # Container definition
│   ├── devcontainer.json
│   └── scripts/        # Setup and automation
├── terraform/          # Target repository (your fork)
│   ├── internal/       # Core Terraform code
│   ├── bin/           # Build outputs
│   └── ...
├── .tasks/            # Task cache (Turborepo pattern)
├── .artifacts/        # Build artifacts
├── .local/            # Local development tools
└── .workspace.json    # Workspace configuration
```

### Why This Pattern?

1. **Clean Separation**: Development environment is separate from target code
2. **Easy Updates**: Can update dev environment without touching target repo
3. **AI-Friendly**: Clear boundaries help AI assistants understand context
4. **Cache Optimization**: Separate caches for different concerns
5. **Industry Standard**: Follows Turborepo/DevContainer best practices

## Development Workflow

### Initial Setup (Automated)
The environment automatically:
- Clones your fork to `/workspace/terraform`
- Sets up Git remotes (origin → fork, upstream → official)
- Creates workspace structure
- Configures task runners and caching

### Contributing Workflow

#### Using the Workflow Manager (Recommended)
```bash
workflow  # Opens interactive menu
# Options:
# 1) Sync with upstream
# 2) Create feature branch
# 3) Prepare for PR (runs all checks)
# 4) Run development server
# 5) Run tests
```

#### Using Task Runner (Turborepo Pattern)
```bash
task build    # Build with caching
task test     # Run tests (depends on build)
task dev      # Development mode (persistent)
```

#### Manual Workflow
```bash
# 1. Sync with upstream
cd /workspace/terraform
git fetch upstream
git checkout main
git merge upstream/main
git push origin main

# 2. Create feature branch
git checkout -b feature/your-feature-name

# 3. Make changes and commit
git add .
git commit -m "Your descriptive commit message"

# 4. Push to fork
git push origin feature/your-feature-name

# 5. Create pull request to upstream via GitHub UI
```

## Testing DevContainer Build Changes

When making changes to the DevContainer setup, test the build using these commands:

### Building the DevContainer
```bash
# Navigate to DevContainer directory
cd C:/repos/dev-env-terraform/.devcontainer

# Build the Docker image (shows last 50 lines for readability)
docker build --target runtime --tag terraform-dev:latest --build-arg BUILDKIT_INLINE_CACHE=1 -f Dockerfile . 2>&1 | tail -50

# Or for full output:
docker build --target runtime --tag terraform-dev:latest --build-arg BUILDKIT_INLINE_CACHE=1 -f Dockerfile .

# Check if build succeeded
docker images terraform-dev:latest
```

### Starting and Testing the Container
```bash
# Start the container
cd C:/repos/dev-env-terraform/.devcontainer
docker-compose up -d terraform-dev

# Verify container is running
docker ps --filter "label=com.docker.compose.project=dev-env-terraform"

# Test post-create script
docker exec devcontainer-terraform-dev-1 /bin/bash -c "cd /workspace && /bin/bash /workspace/.devcontainer/scripts/post-create.sh"

# Check container logs for errors
docker logs devcontainer-terraform-dev-1

# Stop and remove container
docker-compose down
```

### Common Build Issues and Fixes

1. **Permission errors with /workspace directory**: 
   - Don't create /workspace subdirectories in Dockerfile
   - Create them in post-create.sh instead (after volume mount)

2. **Build cache not working**:
   - Ensure BUILDKIT_INLINE_CACHE=1 is set
   - Use multi-stage builds to optimize caching

3. **Commands not found in scripts**:
   - Add PATH export at beginning of shell scripts
   - Use full paths like /bin/bash instead of just bash

## Key Commands

### Building Terraform
```bash
# Standard build
tfbuild  # Alias for: go build -o bin/terraform .

# Build without dev flag (for release-like builds)
go build -ldflags "-w -s -X 'github.com/hashicorp/terraform/version.dev=no'" -o bin/terraform .

# Build with experimental features
go build -ldflags "-w -s -X 'main.experimentsAllowed=yes'" -o bin/terraform-experimental .

# Debug build (with symbols)
go build -gcflags="all=-N -l" -o bin/terraform-debug .
```

### Testing
```bash
# Run unit tests for specific packages
go test ./internal/terraform/...
go test ./internal/command/...
go test ./internal/configs/...
go test ./internal/backend/...

# Run a single test
go test -run TestContextPlan ./internal/terraform

# Run tests with verbose output
go test -v ./internal/terraform

# Run tests with race detection
go test -v -race ./internal/terraform/...

# Run acceptance/integration tests (requires external services)
TF_ACC=1 go test -v -timeout=30m ./internal/command/e2etest/...

# Run tests with coverage
go test -coverprofile=coverage.out ./...
go tool cover -html=coverage.out -o coverage.html
```

### Code Quality Checks (REQUIRED before PR)
```bash
# Run ALL checks (recommended before committing)
make fmtcheck && make importscheck && make vetcheck && make staticcheck

# Individual checks:
make fmtcheck       # Format check
make importscheck   # Import organization check
make vetcheck       # Go vet check
make staticcheck    # Static analysis
make exhaustive     # Exhaustive enum switches check
make copyright      # Check copyright headers
make copyrightfix   # Fix copyright headers
```

### Code Generation
```bash
# Generate dynamically generated source files
make generate

# Generate protobuf stubs (requires protoc)
make protobuf

# Sync module dependencies
make syncdeps
```

## Architecture Overview

### Core Components

1. **CLI Layer** (`internal/command/`)
   - Entry point for all terraform commands
   - Parses arguments and constructs operations
   - Maps user commands to backend operations

2. **Backend System** (`internal/backend/`)
   - Manages state storage and retrieval
   - Local backend executes operations locally
   - Remote backends (cloud, remote) execute remotely
   - State managers handle persistence (`internal/states/statemgr/`)

3. **Configuration Loading** (`internal/configs/`)
   - Parses HCL configuration files
   - Builds configuration tree from root + child modules
   - Validates configuration syntax and semantics
   - Module loader handles module installation (`internal/initwd/`)

4. **Terraform Context** (`internal/terraform/`)
   - Core execution engine
   - Coordinates plan/apply/destroy operations
   - Manages provider plugins and state
   - Key files: `context.go`, `context_plan.go`, `context_apply.go`

5. **Graph Engine** (`internal/terraform/` and `internal/dag/`)
   - Builds directed acyclic graphs for operations
   - Different graph builders for different operations
   - Graph transforms modify the graph
   - Graph walker executes vertices respecting dependencies

6. **Provider Interface** (`internal/providers/`, `internal/plugin/`, `internal/plugin6/`)
   - Manages communication with provider plugins
   - Handles resource CRUD operations
   - Schema management and validation

7. **State Management** (`internal/states/`)
   - Tracks infrastructure state
   - Manages resource instances and attributes
   - Handles state locking and consistency

### Key Execution Flow

1. Command receives user input → creates Operation
2. Backend receives Operation → loads configuration and state
3. Context is created with config + state
4. Graph builder creates execution graph based on operation type
5. Graph walker executes vertices (resources, data sources, etc.)
6. Each vertex interacts with providers and updates state
7. Final state is persisted by backend

## Testing Guidelines

### Test Structure
- Unit tests are colocated with code (`*_test.go` files)
- E2E tests are in `e2etest` subdirectories
- Test fixtures are in `testdata/` directories
- Mock providers and provisioners available for testing
- Equivalence tests in `testing/equivalence-tests/`

### Running Tests with VS Code Tasks
Press `F1` → `Tasks: Run Task` and select:
- **Run Tests** - Run all tests
- **Run Tests (Race)** - Run with race detection
- **Run Single Test (Interactive)** - Run specific test
- **Run E2E Tests** - Run end-to-end tests
- **Run Coverage Report** - Generate coverage HTML

### Writing Tests
```go
// Example test structure
func TestContextPlan_basic(t *testing.T) {
    m := testModule(t, "plan-basic")
    p := testProvider("test")
    
    ctx := testContext2(t, &ContextOpts{
        Config: m,
        Providers: map[addrs.Provider]providers.Factory{
            addrs.NewDefaultProvider("test"): testProviderFuncFixed(p),
        },
    })
    
    plan, diags := ctx.Plan()
    assertNoErrors(t, diags)
    // ... assertions
}
```

## Development Environment Features

### Available Services (Docker Compose Profiles)

Start services as needed:
```bash
# AWS testing with LocalStack
docker-compose --profile aws-testing up -d

# Azure testing with Azurite
docker-compose --profile azure-testing up -d

# Backend testing (PostgreSQL, Consul)
docker-compose --profile backend-testing up -d

# S3-compatible storage (MinIO)
docker-compose --profile storage-testing up -d
```

### VS Code Integration

#### Debug Configurations
- **Debug Terraform CLI** - Debug `terraform plan`
- **Debug Terraform Apply** - Debug `terraform apply`
- **Debug Terraform Init** - Debug `terraform init`
- **Debug Current Test** - Debug test under cursor
- **Debug All Tests in Package** - Debug package tests

#### Task Automation
Access via `F1` → `Tasks: Run Task`:
- Build tasks (standard, debug, experimental)
- Test tasks (unit, race, acceptance, E2E)
- Code quality checks
- Service management
- Git operations

### Helpful Aliases
```bash
tf          # Run compiled Terraform binary
tfdev       # Run Terraform with DEBUG logging
tfbuild     # Rebuild Terraform
tfcheck     # Run format and vet checks
tftest      # Run tests
tfhelp      # Show all available commands
cdtf        # Navigate to Terraform source
test-unit   # Run unit tests with race detection
test-acc    # Run acceptance tests
```

## Claude Code Integration

### MCP Servers Available
- **GitHub MCP**: Full GitHub API access for PR management
- **Context7 MCP**: Documentation retrieval for any library

### Terraform Development Subagents

This environment includes specialized AI subagents for Terraform development:

#### Available Subagents

1. **terraform-orchestrator** - Coordinates complex multi-step tasks
2. **terraform-core-analyzer** - Graph engine and execution flow expert
3. **terraform-provider-specialist** - Provider plugin system specialist
4. **terraform-state-manager** - State management and backend expert
5. **terraform-config-parser** - HCL parsing and configuration specialist
6. **terraform-test-engineer** - Testing patterns and automation expert
7. **terraform-performance-optimizer** - Performance analysis specialist

#### Using Subagents

Reference agents directly in your Claude Code requests:
```
"Have terraform-core-analyzer explain the graph building process"
"Use terraform-test-engineer to create unit tests for this feature"
"Get terraform-provider-specialist to review the plugin interface"
```

#### Multi-Agent Workflows

For complex tasks, agents work together:
- **Feature Implementation**: orchestrator → analyzer → test-engineer
- **Bug Investigation**: test-engineer + analyzer (parallel)
- **Performance Optimization**: optimizer + analyzer (parallel)

#### Agent Commands
```bash
agent-list              # List all available agents
agent-launch <name>     # Launch specific agent
agent-workflow feature  # Run feature implementation workflow
agent-help             # Show agent help

# Quick access aliases
tf-core                # Launch core analyzer
tf-provider            # Launch provider specialist
tf-state               # Launch state manager
tf-config              # Launch config parser
tf-test                # Launch test engineer
tf-perf                # Launch performance optimizer
```

### Working Directories
```bash
# Workspace root (industry standard structure)
/workspace/                  # Root workspace directory
/workspace/terraform/        # Target repository (Terraform source)
/workspace/.devcontainer/    # Development environment
/workspace/.tasks/          # Task cache (Turborepo pattern)
/workspace/.artifacts/      # Build outputs
/workspace/.local/          # Local development tools

# Symbolic links for convenience
/workspace/src              # -> /workspace/terraform

# Host filesystem access (read-only)
/mnt/c/repos               # Windows C: drive
/mnt/d                     # Windows D: drive
```

### File Access Patterns
```bash
# For editing Terraform source
/workspace/terraform/internal/terraform/context.go
/workspace/src/internal/terraform/context.go  # Same via symlink

# For build outputs (separated from source)
/workspace/.artifacts/bin/terraform

# For task caching
/workspace/.tasks/build/.completed
/workspace/.tasks/test/.completed

# For referencing host files (read-only)
/mnt/c/repos/other-project/example.tf
```

### Task Management (Industry Best Practice)
```bash
# Using task runner (Turborepo-inspired)
task build     # Cached build
task test      # Cached test with dependencies
task dev       # Persistent development mode

# Direct access to task runner
/workspace/.local/task-runner.sh <task-name>

# Interactive workflow manager
workflow       # GUI-like interface for common tasks
```

## Important Contribution Guidelines (HashiCorp Requirements)

### Complete PR Workflow

Use the automated workflow helper:
```bash
pr-prepare  # Runs all checks, tests, and prepares for PR
```

Or follow manually:

### 1. Before Starting Work
- **Create an issue first** - Discuss changes before implementing
- **Get feedback** - Ensure approach aligns with project goals
- **Check CLA status** - You'll need to sign HashiCorp's CLA

### 2. Required Quality Checks (MUST PASS)
```bash
# Run all at once:
make fmtcheck importscheck vetcheck staticcheck copyright

# Or individually:
make fmtcheck       # Format check
make importscheck   # Import organization
make vetcheck       # Go vet analysis
make staticcheck    # Static analysis
make copyright      # Copyright headers

# Generate required files:
make generate       # Generated Go code
make protobuf       # Protocol buffer files
```

### 3. Required Tests (MUST PASS)
```bash
# Unit tests (required)
go test ./...

# Race condition tests (required for core packages)
go test -race ./internal/terraform ./internal/command ./internal/states

# E2E tests (recommended)
TF_ACC=1 go test -v ./internal/command/e2etest
```

### 4. Changelog Requirements
For user-facing changes, create a changelog entry:
```bash
npx changie new
# Select appropriate type: NEW FEATURES, ENHANCEMENTS, BUG FIXES, etc.
```

### 5. Sync and Submit
```bash
# Sync with upstream
git fetch upstream
git rebase upstream/main

# Push to your fork
git push origin feature-branch

# Create PR at:
# https://github.com/hashicorp/terraform/compare/main...JosiahSiegel:terraform:feature-branch
```

### Contribution Helper Commands
```bash
pr-prepare      # Complete PR preparation workflow
pr-checks       # Run all code quality checks
pr-test         # Run required tests
pr-sync         # Sync with upstream/main
pr-changelog    # Create changelog entry
pr-status       # Show branch and changes
contribution-help  # Show all helper commands

# Quick fixes:
tf-fmt          # Auto-format code
tf-generate     # Regenerate code and protobuf
tf-allchecks    # Run all quality checks
```

### HashiCorp Specific Requirements

1. **CLA Required** - Sign the Contributor License Agreement on first PR
2. **Small PRs** - One change per PR, easier to review
3. **Issue First** - Discuss in issue before implementing
4. **Changelog** - Required for user-facing changes
5. **Tests** - New features need tests, bug fixes need regression tests
6. **Patience** - Reviews may take time, especially without linked issue

### Common PR Rejection Reasons

1. **No associated issue** - Create issue first
2. **Failed checks** - Must pass all automated checks
3. **Missing tests** - All changes need test coverage
4. **Too large** - Break into smaller PRs
5. **License issues** - Dependencies must be MPL v2, MIT, or BSD

## Quick Reference

### Makefile Targets
```bash
make             # Show help
make build       # Build Terraform
make test        # Run tests
make generate    # Generate code
make protobuf    # Generate protobuf
make fmtcheck    # Check formatting
make fmt         # Format code
make vetcheck    # Run go vet
make staticcheck # Static analysis
```

### Environment Variables
```bash
TF_LOG=DEBUG                        # Enable debug logging
TF_LOG_PATH=/workspace/logs/tf.log  # Log to file
TF_ACC=1                            # Enable acceptance tests
TERRAFORM_DEV=1                     # Development mode
```

### Git Operations
```bash
# Sync with upstream
git fetch upstream && git merge upstream/main

# Create PR branch
git checkout -b fix/issue-description

# Commit with sign-off
git commit -s -m "backend: Fix state locking issue"

# Push to fork
git push origin fix/issue-description
```

## Getting Help

### Resources
- [Terraform Contributing Guide](https://github.com/hashicorp/terraform/blob/main/.github/CONTRIBUTING.md)
- [Terraform Architecture Docs](https://github.com/hashicorp/terraform/blob/main/docs/architecture.md)
- [Building Terraform](https://github.com/hashicorp/terraform/blob/main/BUILDING.md)

### VS Code Commands
- `tfhelp` - Show all terraform dev commands
- `claude-status` - Check Claude Code integration
- `F1` → `Tasks: Run Task` - Access all automation

### Testing Services
- LocalStack: http://localhost:4566
- Azurite: http://localhost:10000-10002
- PostgreSQL: postgresql://terraform:terraform@localhost:5432/terraform_backend
- Consul: http://localhost:8500
- MinIO: http://localhost:9001 (minioadmin/minioadmin)

## Development Tips

1. **Use the debugger**: Set breakpoints and use VS Code's debugging features
2. **Run focused tests**: Use `-run TestName` to run specific tests quickly
3. **Check logs**: Terraform logs are in `/workspace/logs/`
4. **Use git hooks**: Pre-commit hooks help catch issues early
5. **Profile performance**: Use `go test -bench` for performance testing
6. **Incremental builds**: `go build` is incremental, full rebuilds rarely needed

Remember: This environment is optimized for Terraform Core development. All tools, paths, and configurations are set up to follow HashiCorp's contribution guidelines.