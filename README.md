# Terraform Development Environment

A comprehensive DevContainer setup for Terraform Core development, providing all necessary tools, dependencies, and services for building, testing, and debugging Terraform.

## Features

- **Go 1.23** development environment (matching Terraform's requirements)
- **Multi-stage optimized Docker build** for fast rebuilds with caching
- **Pre-installed Terraform** and HashiCorp tools
- **Cloud provider CLIs** (AWS, Azure, GCP)
- **Testing infrastructure** (LocalStack, Azurite, PostgreSQL, Consul, MinIO)
- **Development tools** (protoc, Go tools, linters, formatters)
- **VS Code integration** with debugging configurations
- **Docker-in-Docker** support for provider testing

## Prerequisites

- Docker Desktop or Docker Engine
- Visual Studio Code with Dev Containers extension
- Git
- At least 8GB RAM and 4 CPU cores allocated to Docker

## Quick Start

1. **Clone this repository:**
   ```bash
   git clone https://github.com/JosiahSiegel/dev-env-terraform.git
   ```

2. **Clone your Terraform fork (if not already done):**
   ```bash
   git clone https://github.com/JosiahSiegel/terraform.git
   ```

3. **Pre-build cache layers (recommended for faster builds):**
   ```bash
   # Windows
   cd dev-env-terraform\.devcontainer
   prebuild.bat
   
   # Linux/Mac
   cd dev-env-terraform/.devcontainer
   ./prebuild.sh
   ```
   This step is optional but highly recommended. It pre-builds all Docker layers (~10-15 minutes) so the DevContainer opens much faster.

4. **Open in VS Code:**
   ```bash
   cd dev-env-terraform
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

1. **Debug Terraform CLI** - Debug `terraform plan` command
2. **Debug Terraform Apply** - Debug `terraform apply` command
3. **Debug Terraform Init** - Debug `terraform init` command
4. **Debug Current Test** - Debug the test under cursor
5. **Debug All Tests in Package** - Debug all tests in current package
6. **Debug E2E Tests** - Debug end-to-end tests

### How to Debug

1. Set breakpoints in the code
2. Press `F5` or go to Run → Start Debugging
3. Select the appropriate configuration
4. The debugger will stop at breakpoints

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
- `tftest` - Run tests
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
- Check Go version: `go version` (should be 1.23.x)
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

## Claude Code Integration

This development environment is configured to work seamlessly with Claude Code installed on your host machine.

### Quick Start
```bash
# Start Claude Code on your host with workspace access
claude --add-dir C:/repos/terraform --add-dir C:/repos/dev-env-terraform
```

The environment automatically:
- Mounts host drives for file access (`/mnt/c`, `/mnt/d`)
- Includes MCP servers (GitHub, Context7) from your host configuration
- Provides helper commands and VS Code integration

See `CLAUDE_CODE_SETUP.md` for detailed setup and usage instructions.
See `CLAUDE.md` for comprehensive development guidance.

## Contributing to HashiCorp Terraform

This environment is fully configured for contributing to upstream Terraform. 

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
  go version  # Should be 1.23.x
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