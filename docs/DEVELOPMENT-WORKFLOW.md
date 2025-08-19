# Official Terraform Development Workflow

This document outlines the official Terraform development workflow as implemented in this DevContainer, directly aligned with the [Terraform Contributing Guide](https://github.com/hashicorp/terraform/blob/main/.github/CONTRIBUTING.md).

## Workflow Overview

```mermaid
flowchart LR
    A[Setup Environment] --> B[Build Terraform]
    B --> C[Make Changes]
    C --> D[Run Tests]
    D --> E[PR Checks]
    E --> F[Submit PR]
```

### With MCP Integration (Claude Code)
Claude can execute this workflow directly using MCP tools:
1. **`container_status`** - Verify environment setup
2. **`terraform_build`** - Build Terraform
3. **File operations** - Make code changes
4. **`terraform_test`** - Run tests with options
5. **`container_exec`** - Run PR checks
6. **`container_exec`** - Git operations

## 1. Environment Setup ✅

The DevContainer provides:
- **Go 1.25** - Matches latest `.go-version` in Terraform repo
- **Delve v1.25.1** - Compatible debugger for Go 1.25
- **All required tools** - protoc, Go tools, static analyzers
- **Configured Git** - Ready for contributions
- **Windows filesystem handling** - Automatic detection and workarounds

## 2. Building Terraform

### With MCP Tools (Claude Code)
When using Claude Code, use the MCP tools:
- **`terraform_build`** - Build with options (clean, debug)
- **`container_exec`** - Run make targets or custom builds

### Quick Commands (Preserve Working Directory)
```bash
# Quick build - preserves your current location
tfbuild

# Install to GOPATH/bin
tfinstall

# Debug build with symbols
tfdebug
```

### Official Methods (from CONTRIBUTING.md)
```bash
cd /workspace/terraform

# Standard build - installs to $GOPATH/bin
go install .

# Build in current directory
go build -o terraform .

# Debug build with symbols
go build -gcflags="all=-N -l" -o terraform-debug .
```

## 3. Required PR Checks

From [CONTRIBUTION_CHECKLIST.md](https://github.com/hashicorp/terraform/blob/main/CONTRIBUTION_CHECKLIST.md):

### Code Quality (ALL REQUIRED)
```bash
make fmtcheck        # Check formatting
make importscheck    # Check imports
make vetcheck        # Go vet analysis
make staticcheck     # Static analysis
make copyright       # Copyright headers
make generate        # Generated code
make protobuf        # Protocol buffers
```

### Quick Commands
```bash
tfcheck              # Runs fmtcheck + vetcheck
tffmt                # Just formatting check
tfvet                # Just vet check
tfstatic             # Static analysis
tfgen                # Code generation
tfproto              # Protocol buffers
```

### Testing (ALL REQUIRED)

#### With MCP Tools (Claude Code)
```
Use terraform_test with parameters:
- package: "./internal/terraform"
- race: true (for PR requirements)
- short: true (for quick tests)
- verbose: true (for debugging)
- acceptance: true (for TF_ACC tests)
```

#### Manual Commands
```bash
# Quick test (2 minutes) - best for iteration
tftest-quick

# Standard test (10 minutes) - recommended
tftest

# Full test suite (30+ minutes)
tftest-full

# Race condition tests (REQUIRED for PRs)
tftest-race
# or: go test -race ./internal/terraform ./internal/command ./internal/states

# Acceptance tests (when applicable)
TF_ACC=1 go test ./...
```

## 4. VS Code Integration

### Tasks (Ctrl+Shift+P → "Tasks: Run Task")

| Task | Description | Command |
|------|-------------|---------|
| 🔨 Build | Build Terraform | `go build -o terraform` |
| ✅ Test | Run short tests | `go test -short ./...` |
| 🔍 Check | Run all quality checks | `make fmtcheck && make importscheck && make vetcheck && make staticcheck` |
| 🎯 Race Tests | Race detection tests | `go test -race ./internal/terraform ./internal/command ./internal/states` |
| 📋 PR Ready | Complete PR workflow | Runs all checks and tests |
| 🧪 Validate Workflow | Validate environment | Runs validation test |

### Debug Configurations (F5)

1. **Debug Terraform Version** - Simple test (no setup)
2. **Debug Terraform Plan (test dir)** - Debug plan command
3. **Debug Terraform Apply (test dir)** - Debug apply command
4. **Debug Terraform Init (test dir)** - Debug init command
5. **Run selected test** - Debug highlighted test
6. **Debug Test Package** - Debug package tests
7. **Debug Core/Command/States Tests (Race)** - With race detection
8. **Debug E2E Cloud Tests** - End-to-end tests
9. **Connect to dlv server** - Connect to remote debug session

## 5. Validation Testing

Run the validation test to ensure your environment is aligned:

```bash
# Inside container (recommended)
bash /workspace/.devcontainer/tests/validate-inside-container.sh

# Or use VS Code task
# F1 → "Tasks: Run Task" → "🧪 Validate Workflow"
```

## 6. Making Changes

### File Organization
```
/workspace/terraform/
├── internal/          # Core implementation
│   ├── terraform/     # Core engine
│   ├── command/       # CLI commands
│   ├── states/        # State management
│   └── providers/     # Provider interfaces
├── website/          # Documentation
├── scripts/          # Build scripts
└── tools/           # Development tools
```

### Common Development Tasks

#### Adding a New Feature
```bash
# 1. Create feature branch
git checkout -b feature/my-feature

# 2. Make changes
vim internal/terraform/my_feature.go

# 3. Build and test
tfbuild
tftest-quick

# 4. Run full checks
tfcheck
tftest-race

# 5. Commit with sign-off
git commit -s -m "terraform: Add my feature"
```

#### Fixing a Bug
```bash
# 1. Write failing test first
vim internal/terraform/my_test.go

# 2. Run test to confirm it fails
go test -run TestMyBug ./internal/terraform

# 3. Fix the bug
vim internal/terraform/buggy_code.go

# 4. Verify fix
go test -run TestMyBug ./internal/terraform
tftest-quick

# 5. Run full test suite
tftest
```

## 7. Submitting a PR

### Pre-Submission Checklist
```bash
# Run all required checks
make fmtcheck
make importscheck
make vetcheck
make staticcheck
make copyright

# Run required tests
tftest-race

# Or use the all-in-one command
pr-prepare
```

### Creating the PR
1. Push to your fork
2. Create PR against `hashicorp/terraform:main`
3. Fill out PR template completely
4. Sign the CLA if first contribution
5. Link related issue(s)

## 8. Windows-Specific Considerations

The environment automatically handles Windows filesystem issues:

- **Permission tests skipped**: Tests requiring chmod are automatically skipped
- **Line endings**: Git configured for proper CRLF handling
- **Mount detection**: Detects 9p, cifs, drvfs mounts
- **Test commands**: `tftest` commands include Windows workarounds

## 9. GitHub Actions Integration

### Automated Workflows
- **terraform-alignment.yml**: Monitors Go version changes
- **validate-devcontainer.yml**: Validates container build
- **cleanup-packages.yml**: Manages container registry

### Container Registry
- Images published to `ghcr.io`
- Automatic cleanup keeps last 5 versions
- Optimized caching for faster builds

## 10. Performance Tips

### Build Performance
```bash
# Use cached build
tfbuild  # Faster than go build

# Clear cache if needed
go clean -cache
```

### Test Performance
```bash
# Start with quick tests
tftest-quick  # 2 minutes

# Then standard tests
tftest        # 10 minutes

# Full suite only when needed
tftest-full   # 30+ minutes
```

### Docker Performance
- Allocate at least 8GB RAM to Docker
- Use WSL2 on Windows for best performance
- Container uses cached mounts for dependencies

## Quick Reference Card

### Essential Commands
```bash
tfbuild         # Build Terraform
tftest-quick    # Quick test (2m)
tftest          # Standard test (10m)
tfcheck         # Run checks
pr-prepare      # Full PR prep
```

### Navigation
```bash
cdtf            # Go to Terraform source
cdws            # Go to workspace
cddev           # Go to DevContainer
```

### Debugging
```bash
F5              # Start debugging
Ctrl+Shift+D    # Debug panel
F9              # Toggle breakpoint
F10             # Step over
F11             # Step into
```

## Recent Updates (Terraform v1.10.x)

- Go version: 1.25
- Delve debugger: v1.25.1
- All tf* commands preserve working directory
- Windows filesystem issues auto-handled
- GitHub Actions use container registry
- Package retention: 5 versions
- Test directory auto-initialization