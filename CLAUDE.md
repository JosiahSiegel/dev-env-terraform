# CLAUDE.md - DevContainer Environment

This is a Terraform development environment running in a Docker container, fully aligned with the official Terraform repository requirements.

## Environment Details

- **Container OS**: Ubuntu Linux (Bookworm)
- **Go Version**: 1.25.x (matches official Terraform requirement)
- **Delve Version**: 1.25.1 (compatible with Go 1.25)
- **Terraform Source**: /workspace/terraform
- **Host Drives**: Mounted at /mnt/c and /mnt/d (read-only)
- **Working Directory**: /workspace

## Available Tools

### Core Development Tools
- Go 1.25 compiler and tools
- Terraform (built from source)
- Delve debugger v1.25.1
- Protocol Buffer compiler (protoc)
- Git with safe.directory configured

### Cloud Provider CLIs
- AWS CLI v2
- Azure CLI
- Google Cloud SDK
- HashiCorp tools: Vault, Consul, Packer, Nomad
- Docker (via Docker-in-Docker)

### Code Quality Tools
- gofmt, goimports
- staticcheck
- yamllint, shellcheck
- jq, yq

## Development Commands

### Build Commands
- `tfbuild` - Build Terraform from source (preserves working directory)
- `tfinstall` - Install Terraform to GOPATH/bin
- `tfdebug` - Build with debug symbols
- `make generate` - Generate Go code
- `make protobuf` - Generate protobuf files

### Test Commands
- `tftest` - Run short tests (10m timeout, skips Windows filesystem issues)
- `tftest-quick` - Run core tests only (2m timeout)
- `tftest-full` - Run ALL tests (30+ minutes)
- `tftest-race` - Run tests with race detection
- `tftest-short` - Run short tests (5m timeout)
- `tftest-pkg` - Run tests in current package

### Code Quality Commands
- `tfcheck` - Run format and vet checks
- `tffmt` - Check formatting
- `tfvet` - Run go vet
- `tfstatic` - Run static analysis
- `make fmtcheck` - Check formatting (official)
- `make importscheck` - Check imports
- `make vetcheck` - Run vet (official)
- `make staticcheck` - Run static analysis (official)

### Code Generation
- `tfgen` - Run code generation
- `tfproto` - Generate protocol buffers
- `make generate` - Official code generation
- `make protobuf` - Official protobuf generation

### Navigation
- `cdtf` - Go to Terraform source
- `cdws` - Go to workspace root
- `cddev` - Go to DevContainer config

## Debugging in VS Code

### Debug Configurations
1. **Debug Terraform Version** - Simple test (no setup needed)
2. **Debug Terraform Plan (test dir)** - Debug plan with test configuration
3. **Debug Terraform Apply (test dir)** - Debug apply
4. **Debug Terraform Init (test dir)** - Debug init
5. **Run selected test** - Debug specific test
6. **Debug Test Package** - Debug package tests
7. **Debug Core/Command/States Tests (Race)** - With race detection
8. **Debug E2E Cloud Tests** - End-to-end tests
9. **Connect to dlv server** - Attach to remote debugger

### Test Directory
- Location: `/workspace/terraform-test`
- Auto-initialized when debugging
- Contains simple null_resource for testing
- Lock file pre-configured

## File Access

Claude Code has access to:
- `/workspace` - Main workspace directory
- `/workspace/terraform` - Terraform source code
- `/workspace/terraform-test` - Debug test directory
- `/workspace/.devcontainer` - DevContainer configuration
- `/mnt/c` - Windows C: drive (read-only)
- `/mnt/d` - Windows D: drive (read-only)

## GitHub Actions Workflows

### Active Workflows
1. **terraform-alignment.yml** - Monitors Go version changes in official repo
2. **validate-devcontainer.yml** - Validates DevContainer build and tests
3. **cleanup-packages.yml** - Manages container registry storage

### Package Management
- Container images published to GitHub Container Registry (ghcr.io)
- Automatic cleanup keeps only last 5 versions
- Daily scheduled cleanup at 2 AM UTC

## Windows-Specific Fixes

The environment handles Windows filesystem issues:
- Automatically detects Windows mounts (9p, cifs, drvfs)
- Skips permission-based tests on Windows filesystems
- Handles chmod operations gracefully
- Test commands include Windows filesystem detection

## PR Contribution Workflow

### Commands for Contributing
- `pr-prepare` - Complete PR preparation
- `pr-checks` - Run all required checks
- `pr-test` - Run required test suite
- `pr-sync` - Sync with upstream/main
- `pr-changelog` - Create changelog entry

### Required Checks (per CONTRIBUTION_CHECKLIST.md)
1. `make fmtcheck` - Format check
2. `make importscheck` - Import check
3. `make vetcheck` - Vet check
4. `make staticcheck` - Static analysis
5. `make copyright` - Copyright headers
6. Race detection tests for core packages

## MCP Server Integration

### Available MCP Servers
- **GitHub MCP** - Repository operations
- **Context7 MCP** - Documentation lookup
- **Terraform Helper** - Local Terraform assistance

### MCP Commands
Access via Claude Code for:
- Creating/managing GitHub issues and PRs
- Searching documentation
- Running Terraform operations

## Performance Optimizations

### Build Caching
- Turborepo-style task caching in `.tasks/`
- Go module cache persisted in volume
- Docker layer caching enabled

### Parallel Execution
- Make commands support parallel execution
- Test suites can run in parallel
- Build artifacts cached in `.artifacts/`

## Troubleshooting

### Common Issues

1. **tftest fails with "FAIL"**
   - Normal on Windows filesystems
   - Use `tftest-quick` for faster results
   - Check for timeout issues (10m default)

2. **Debugging error "Delve is too old"**
   - Already fixed with Delve v1.25.1
   - Rebuild container if seeing this error

3. **Permission denied during tests**
   - Windows filesystem limitation
   - Tests automatically skip chmod operations
   - Use WSL2 for full compatibility

4. **Build fails with go.mod error**
   - Ensure you're in correct directory
   - Run `cd /workspace/terraform` first
   - Use `tfbuild` command instead

## Environment Variables

Key variables set:
- `GOPATH=/go`
- `GO111MODULE=on`
- `CGO_ENABLED=0`
- `TERRAFORM_DEV=1`
- `TF_ACC_TERRAFORM_PATH=/workspace/.artifacts/bin/terraform`
- `PATH` includes `/workspace/.artifacts/bin`

## Best Practices

1. **Use tf* commands** - They handle directory changes automatically
2. **Start with tftest-quick** - Fastest feedback loop (2 minutes)
3. **Use VS Code tasks** - F1 → "Tasks: Run Task" for common operations
4. **Debug with "Version" first** - Simplest debug configuration
5. **Check pr-checks before push** - Ensures PR will pass CI

## Recent Updates (Based on Terraform v1.10.x)

- Go version updated to 1.25
- Delve debugger updated to v1.25.1
- All tf* commands preserve working directory
- Windows filesystem issues automatically handled
- GitHub Actions optimized with container registry
- Package retention policy implemented (keeps 5 versions)
- Test directory auto-initialization for debugging