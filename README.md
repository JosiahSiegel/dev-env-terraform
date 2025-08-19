# Terraform Development Environment (DevContainer)

A fully configured development container for contributing to [Terraform Core](https://github.com/hashicorp/terraform), aligned with the official development workflow from the Terraform repository.

> **⚠️ CRITICAL**: Read [TERRAFORM_FORK_WORKFLOW.md](TERRAFORM_FORK_WORKFLOW.md) first! Your terraform fork at `C:\repos\terraform` must stay clean for PRs. All development tools stay in this repository.

## 📖 Documentation

- **[TERRAFORM_FORK_WORKFLOW.md](TERRAFORM_FORK_WORKFLOW.md)** - ⚠️ **READ FIRST** - Fork workflow and separation
- **[docs/](docs/)** - All technical documentation
- **[CLAUDE.md](CLAUDE.md)** - MCP integration for Claude Code users
- **[docs/MCP_CAPABILITIES.md](docs/MCP_CAPABILITIES.md)** - Complete MCP tool reference
- **[docs/DEVELOPMENT-WORKFLOW.md](docs/DEVELOPMENT-WORKFLOW.md)** - Official Terraform workflow

## ✅ Features

- **Go 1.25** - Matches Terraform's latest `.go-version` requirement
- **Official Build Tools** - All Makefile commands from Terraform repo
- **Debugging** - Delve v1.25.1 debugger pre-configured with VS Code (Go 1.25 compatible)
- **Testing** - Unit tests, race detection, acceptance tests
- **PR Requirements** - All checks from `CONTRIBUTION_CHECKLIST.md`
- **Cloud provider CLIs** (AWS, Azure, GCP)
- **Testing infrastructure** (LocalStack, Azurite, PostgreSQL, Consul, MinIO)
- **Docker-in-Docker** support for provider testing

## Prerequisites

- Docker Desktop or Docker Engine
- Visual Studio Code with Dev Containers extension
- Git
- Node.js (for Claude Code MCP integration)
- At least 8GB RAM and 4 CPU cores allocated to Docker

## Quick Start

1. **Clone this repository:**
   ```bash
   git clone https://github.com/JosiahSiegel/dev-env-terraform.git
   cd dev-env-terraform
   ```

2. **Setup for Claude Code (one command for all platforms):**
   ```bash
   bash setup.sh
   ```
   This works on Windows (Git Bash), macOS, and Linux. It installs MCP server dependencies and verifies everything is ready.

3. **Clone your Terraform fork (if not already done):**
   ```bash
   git clone https://github.com/JosiahSiegel/terraform.git
   ```

4. **Open in VS Code:**
   ```bash
   code .
   ```

5. **Start the Dev Container:**
   - Press `F1` and select "Dev Containers: Reopen in Container"
   - Or click the green button in the bottom-left corner and select "Reopen in Container"

6. **Wait for initialization:**
   - The container will build (first time takes ~10-15 minutes)
   - Post-create scripts will set up the environment
   - Terraform will be built automatically if source is available


## Directory Structure

```
/workspace/
├── .devcontainer/       # Development environment (this repo)
├── terraform/          # Target repository (your fork)
├── .tasks/            # Task cache (Turborepo pattern)
├── .artifacts/        # Build artifacts
├── .local/            # Local development tools
└── src/               # Symlink to terraform/ for convenience
```

## Available Commands

### Building Terraform

```bash
# Quick build (with caching)
tfbuild
# or: task build

# Build with debug symbols
go build -gcflags="all=-N -l" -o /workspace/.artifacts/bin/terraform-debug .

# Build without dev flag
go build -ldflags "-w -s -X 'github.com/hashicorp/terraform/version.dev=no'" -o /workspace/.artifacts/bin/terraform .

# Build with experimental features
go build -ldflags "-w -s -X 'main.experimentsAllowed=yes'" -o /workspace/.artifacts/bin/terraform-experimental .
```

### Running Tests

```bash
# Unit tests
go test ./internal/terraform/...

# Single test
go test -run TestContextPlan ./internal/terraform

# Tests with race detection
go test -v -race ./...

# Acceptance tests (requires credentials)
TF_ACC=1 go test -v -timeout=30m ./internal/cloud/e2e/...

# E2E tests with specific version
TFE_TOKEN=<token> TFE_HOSTNAME=<hostname> TF_ACC=1 go test ./internal/cloud/e2e/... \
  -ldflags "-X \"github.com/hashicorp/terraform/version.Prerelease=<PRE-RELEASE>\""
```

### Code Quality

```bash
# Format check
make fmtcheck

# Import check
make importscheck

# Vet check
make vetcheck

# Static analysis
make staticcheck

# All checks
tfcheck
```

### Code Generation

```bash
# Generate Go code
make generate

# Generate protobuf stubs
make protobuf

# Sync dependencies
make syncdeps
```

## Debugging in VS Code

### Available Debug Configurations

1. **Debug Terraform Version** - Simple test that runs `terraform version` (no setup needed)
2. **Debug Terraform Plan (test dir)** - Debug `terraform plan` command with test configuration
3. **Debug Terraform Apply (test dir)** - Debug `terraform apply` command
4. **Debug Terraform Init (test dir)** - Debug `terraform init` command
5. **Run selected test** - Debug the test under cursor
6. **Debug Test Package** - Debug all tests in current package
7. **Debug Core/Command/States Tests (Race)** - Debug with race detection
8. **Debug E2E Cloud Tests** - Debug end-to-end tests
9. **Connect to dlv server** - Attach to remote debugger

### How to Debug

1. Set breakpoints in the code
2. Press `F5` or go to Run → Start Debugging
3. Select the appropriate configuration (start with "Debug Terraform Version" for testing)
4. The debugger will stop at breakpoints

**Note:** The `terraform-test` directory is automatically initialized for debugging configurations that need it.

## Testing Services

The environment includes optional services for testing various Terraform features:

### AWS Testing (LocalStack)
```bash
# Start LocalStack
docker-compose --profile aws-testing up -d localstack

# Configure AWS CLI for LocalStack
aws configure set aws_access_key_id test
aws configure set aws_secret_access_key test
aws configure set region us-east-1
export AWS_ENDPOINT_URL=http://localhost:4566
```

### Azure Testing (Azurite)
```bash
# Start Azurite
docker-compose --profile azure-testing up -d azurite

# Connection string
export AZURE_STORAGE_CONNECTION_STRING="DefaultEndpointsProtocol=http;AccountName=devstoreaccount1;AccountKey=..."
```

### Backend Testing
```bash
# Start PostgreSQL and Consul
docker-compose --profile backend-testing up -d

# PostgreSQL: postgresql://terraform:terraform@localhost:5432/terraform_backend
# Consul: http://localhost:8500
```

### S3-Compatible Storage (MinIO)
```bash
# Start MinIO
docker-compose --profile storage-testing up -d minio

# Access: http://localhost:9001
# Credentials: minioadmin/minioadmin
```

## Helpful Aliases

The environment includes several aliases for common tasks:

- `tf` - Run compiled Terraform binary
- `tfdev` - Run Terraform with DEBUG logging
- `tfbuild` - Rebuild Terraform (cached)
- `tfcheck` - Run format and vet checks
- `tftest` - Run short tests (10m timeout, skips Windows filesystem issues)
- `tftest-quick` - Run core tests only (2m timeout)
- `tftest-full` - Run ALL tests (30+ minutes)
- `tfhelp` - Show all available commands
- `cdtf` - Navigate to Terraform source
- `test-unit` - Run unit tests with race detection
- `test-acc` - Run acceptance tests
- `workflow` - Interactive workflow manager
- `task` - Task runner with caching
- `workspace-info` - Show workspace structure

## Environment Variables

Key environment variables are pre-configured:

- `GOPATH=/go`
- `GO111MODULE=on`
- `CGO_ENABLED=0` (for static linking)
- `TERRAFORM_DEV=1`
- `TF_ACC_TERRAFORM_PATH=/workspace/.artifacts/bin/terraform`

## Troubleshooting

### Container fails to start
- Ensure Docker has enough resources (8GB RAM, 4 CPU cores)
- Check Docker Desktop is running
- Try rebuilding: "Dev Containers: Rebuild Container"

### Build fails
- Check Go version: `go version` (should be 1.25.x)
- Clear module cache: `go clean -modcache`
- Re-download dependencies: `go mod download`

### Tests fail
- Ensure Terraform is built: `tfbuild`
- Check test requirements (some need cloud credentials)
- Run with verbose output: `go test -v`

### Performance issues
- Increase Docker resources
- Use cached mounts (already configured)
- Consider using WSL2 on Windows

## Advanced Configuration

### Custom Git Configuration
Set environment variables before creating the container:
```bash
export GIT_USER_NAME="Your Name"
export GIT_USER_EMAIL="your.email@example.com"
```

### Persistent Go Module Cache
The Go module cache is persisted in a named volume to speed up builds.

### Adding New Tools
Edit the `Dockerfile` to add new tools, then rebuild the container.

## Contributing

To improve this development environment:

1. Test your changes locally
2. Document new features in this README
3. Submit a pull request with a clear description

## Resources

- [Terraform Contributing Guide](https://github.com/hashicorp/terraform/blob/main/.github/CONTRIBUTING.md)
- [Terraform Architecture](https://github.com/hashicorp/terraform/blob/main/docs/architecture.md)
- [Building Terraform](https://github.com/hashicorp/terraform/blob/main/BUILDING.md)
- [Dev Containers Documentation](https://containers.dev/)

## 🤖 Claude Code Integration

This DevContainer features **automatic Claude Code integration** with full container control!

### 🚀 Simple Setup - Two Steps

**1. Run the MCP bridge setup script once:**
```bash
cd C:\repos\dev-env-terraform
bash scripts/setup-mcp-bridge.sh
```

This single command works on all platforms (Windows Git Bash, macOS, Linux) and:
- ✅ Installs MCP server dependencies
- ✅ Verifies your environment
- ✅ Tests the MCP servers
- ✅ Shows you exactly what tools are available

**2. Open dev-env-terraform in Claude Code:**
```bash
cd C:\repos\dev-env-terraform
claude .
```

### 🎯 How It Works

1. **Project-based configuration** - MCP servers are defined in `.mcp.json`
2. **Automatic loading** - When you open dev-env-terraform in Claude Code, servers load automatically
3. **Container integration** - Claude Agent runs in the container on port 3000
4. **Direct control** - Claude can execute commands without manual intervention
5. **Clean terraform repo** - The terraform fork at `C:\repos\terraform` stays clean for PR submissions

### ✨ Available MCP Tools

#### Primary Development Tools
- `container_exec` - Execute any command in the container
- `terraform_build` - Build Terraform with options (clean, debug)
- `terraform_test` - Run tests with flexible parameters
- `container_status` - Check environment and tool status
- `checkpoint_create/restore` - Save and restore development states
- `terraform_status` - Verify Terraform environment
- `terraform_version` - Check Terraform version

### 📖 Usage Examples with Claude

When working with Claude in this environment, you can use natural language:

#### Building Terraform
```
"Build Terraform from source"
"Compile Terraform with debug symbols"
"Clean and rebuild Terraform"
```
Claude will use the `terraform_build` tool automatically.

#### Running Tests
```
"Run tests for the terraform package"
"Test with race detection enabled"
"Run only short tests"
```
Claude will use the `terraform_test` tool with appropriate parameters.

#### Development Workflow
```
"Check if the environment is ready"
"Save the current state before refactoring"
"Run make generate then build"
```
Claude will use the appropriate MCP tools for each task.

### 🎯 Key Benefits

1. **Direct Control** - Claude can execute commands directly without manual intervention
2. **Project-Specific** - MCP servers load automatically for this project
3. **Intelligent Automation** - Claude chooses the right tool for each task
4. **State Management** - Save and restore development checkpoints
5. **Comprehensive Testing** - Run tests with various configurations

For detailed MCP documentation, see [MCP_CAPABILITIES.md](MCP_CAPABILITIES.md)
- `container_status` - Check environment status
- `checkpoint_create` - Save development state
- `checkpoint_restore` - Restore previous state

### 🔄 How It Works

- **Claude Agent**: Runs automatically in container on port 3000
- **MCP Bridge**: Installed on host, connects Claude to container
- **Full Control**: Claude can build, test, debug, and manage state

[Detailed Setup](docs/CLAUDE_BRIDGE_README.md) | [Architecture](docs/CLAUDE_OPTIMAL_INTEGRATION.md)

## Contributing to HashiCorp Terraform

This environment is fully configured for contributing to upstream Terraform. 

### 🤖 Claude-Assisted Development
With the Container Bridge installed, Claude can:
- Build and test your changes
- Run quality checks before commits
- Execute debugging sessions
- Manage git operations
- Create checkpoints before major changes

### Quick Contribution Workflow

1. **Create an issue first** on https://github.com/hashicorp/terraform/issues
2. **Create feature branch**: `git checkout -b feature/your-feature`
3. **Make changes and test locally**
4. **Run PR preparation**: `pr-prepare` (automated checks and tests)
5. **Push to fork**: `git push origin feature/your-feature`
6. **Create PR** on GitHub (you'll need to sign CLA)

### Contribution Commands

- `pr-prepare` - Complete PR preparation (all checks + tests)
- `pr-checks` - Run all required code quality checks
- `pr-test` - Run required test suite
- `pr-sync` - Sync with upstream/main
- `pr-changelog` - Create changelog entry
- `contribution-help` - Show all helper commands

### VS Code Tasks

Access via `F1` → `Tasks: Run Task`:
- **PR: Prepare for Submission** - Complete workflow
- **PR: Run All Checks** - Quality checks
- **PR: Run Required Tests** - Test suite
- **PR: Sync with Upstream** - Update branch
- **PR: Create Changelog Entry** - For user-facing changes

## Setup Validation Checklist

After starting the DevContainer, verify:

- [ ] Git remotes are configured correctly:
  ```bash
  git remote -v
  # Should show:
  # origin    https://github.com/JosiahSiegel/terraform.git
  # upstream  https://github.com/hashicorp/terraform.git
  ```

- [ ] Terraform builds successfully:
  ```bash
  tfbuild
  tf -version  # or /workspace/.artifacts/bin/terraform -version
  ```

- [ ] Go environment is correct:
  ```bash
  go version  # Should be 1.25.x
  go env GOPATH  # Should be /go
  ```

- [ ] Claude Code integration works:
  ```bash
  claude-status  # Should show integration status
  ls /mnt/c  # Should show C: drive contents
  ls /home/vscode/.config/claude-mcp  # Should show MCP config
  ```

- [ ] VS Code tasks are available:
  - Press `F1` → `Tasks: Run Task`
  - Should see Build, Test, and Claude Code tasks

- [ ] MCP servers are accessible:
  - GitHub MCP for repository operations
  - Context7 MCP for documentation

## License

This development environment setup is provided as-is for Terraform development purposes.