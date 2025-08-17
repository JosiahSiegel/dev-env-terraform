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
