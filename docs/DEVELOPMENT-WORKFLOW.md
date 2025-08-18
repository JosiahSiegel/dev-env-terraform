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

## 1. Environment Setup ✅

The DevContainer provides:
- **Go 1.25** - Matches `.go-version` in Terraform repo
- **All required tools** - Delve, protoc, Go tools
- **Configured Git** - Ready for contributions

## 2. Building Terraform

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

### Testing (ALL REQUIRED)
```bash
# All unit tests
go test ./...

# Race condition tests (REQUIRED for PRs)
go test -race ./internal/terraform ./internal/command ./internal/states

# Acceptance tests (when applicable)
TF_ACC=1 go test ./...
```

## 4. VS Code Integration

### Tasks (Ctrl+Shift+P → "Tasks: Run Task")

| Task | Description | Command |
|------|-------------|---------|
| 🔨 Build | Build Terraform | `go build -o terraform` |
| ✅ Test | Run all tests | `go test ./...` |
| 🔍 Check | Run all quality checks | `make fmtcheck && make importscheck && make vetcheck && make staticcheck` |
| 🎯 Race Tests | Race detection tests | `go test -race ./internal/terraform ./internal/command ./internal/states` |
| 📋 PR Ready | Complete PR workflow | Runs all checks and tests |
| 🧪 Validate Workflow | Validate environment | Runs validation test |

### Debug Configurations (F5)

1. **Run Terraform in debug mode** - Debug `terraform plan/apply/init`
2. **Run selected test** - Debug highlighted test
3. **Connect to dlv server** - Connect to remote debug session

## 5. Validation Testing

Run the validation test to ensure your environment is aligned:

```bash
# Inside container
bash /workspace/.devcontainer/tests/validate-terraform-workflow.sh

# From host
docker run --rm terraform-dev:latest bash -c "bash /workspace/.devcontainer/tests/validate-terraform-workflow.sh"
```

## 6. Making Changes

### File Organization
```
/workspace/terraform/
├── internal/           # Core implementation
│   ├── terraform/      # Core engine
│   ├── command/        # CLI commands
│   └── states/         # State management
├── scripts/            # Build scripts
├── Makefile            # Build targets
└── main.go             # Entry point
```

### Development Cycle
1. Make changes in appropriate files
2. Run `make generate` if modifying generated code
3. Run `make fmtcheck` to verify formatting
4. Build with `go build`
5. Test with `go test ./...`
6. Run race tests before PR

## 7. Debugging

### Using Delve CLI
```bash
# Start debug session
dlv debug . -- plan

# With specific configuration
dlv debug . -- apply -auto-approve
```

### Using VS Code
1. Set breakpoints in code
2. Press F5
3. Select appropriate configuration
4. Debug will stop at breakpoints

## 8. Common Issues & Solutions

### Build Failures
```bash
# Clear module cache
go clean -modcache

# Re-download dependencies
go mod download

# Rebuild
go build -o terraform .
```

### Test Failures
```bash
# Run specific test with verbose output
go test -v -run TestName ./internal/terraform

# Skip slow tests
go test -short ./...
```

### Make Command Issues
```bash
# Ensure you're in Terraform directory
cd /workspace/terraform

# Check script permissions
ls -la scripts/

# Run script directly if make fails
bash scripts/gofmtcheck.sh
```

## 9. PR Submission Checklist

Before submitting a PR:

- [ ] All tests pass: `go test ./...`
- [ ] Race tests pass: `go test -race ./internal/terraform ./internal/command ./internal/states`
- [ ] Format check passes: `make fmtcheck`
- [ ] Import check passes: `make importscheck`
- [ ] Vet check passes: `make vetcheck`
- [ ] Static check passes: `make staticcheck`
- [ ] Copyright check passes: `make copyright`
- [ ] Code generation complete: `make generate`
- [ ] Protobuf generation complete: `make protobuf`
- [ ] Changelog entry added (if user-facing): `npx changie new`

## 10. Resources

- [Official Contributing Guide](https://github.com/hashicorp/terraform/blob/main/.github/CONTRIBUTING.md)
- [Contribution Checklist](https://github.com/hashicorp/terraform/blob/main/CONTRIBUTION_CHECKLIST.md)
- [Debugging Documentation](https://github.com/hashicorp/terraform/blob/main/docs/debugging.md)
- [Building Terraform](https://github.com/hashicorp/terraform/blob/main/BUILDING.md)

## Validation Status

Run validation test to confirm alignment:
```bash
bash /workspace/.devcontainer/tests/validate-terraform-workflow.sh
```

Expected output:
```
✅ All tests passed! The environment is properly configured.
The DevContainer is fully aligned with the official Terraform development workflow and ready for contribution.
```