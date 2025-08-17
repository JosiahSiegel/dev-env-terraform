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
