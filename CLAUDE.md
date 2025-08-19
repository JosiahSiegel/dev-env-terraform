# CLAUDE.md - Terraform DevContainer with MCP Integration

**IMPORTANT**: This environment has MCP (Model Context Protocol) servers that provide direct container control. Use the MCP tools instead of asking for manual commands when possible.

## 🚀 Quick Start for Claude

When working in this environment, you have **direct access** to:
1. **MCP Tools** - Use these for all container operations
2. **File System** - Direct read/write access to the workspace
3. **DevContainer** - Full Ubuntu environment with Go 1.25

## 🛠️ MCP Tools Available

### PRIMARY TOOLS - Use These First!

#### Building Terraform
- **USE**: `terraform_build` tool to compile Terraform
- **DO NOT**: Ask user to run build commands manually
- **Example**: "I'll use the terraform_build tool to compile Terraform with debug symbols"

#### Running Tests
- **USE**: `terraform_test` tool with parameters
- **DO NOT**: Ask user to run test commands manually
- **Example**: "I'll use terraform_test with package='./internal/terraform' and race=true"

#### Executing Commands
- **USE**: `container_exec` tool for any shell command
- **DO NOT**: Tell user to run commands manually
- **Example**: "I'll use container_exec to run 'make generate'"

#### Checking Status
- **USE**: `container_status` tool to verify environment
- **WHEN**: Before starting any major task
- **Example**: "Let me first check the container status"

### Complete MCP Tool Reference

| Tool | Purpose | When to Use |
|------|---------|-------------|
| `terraform_build` | Build Terraform binary | Compiling Terraform |
| `terraform_test` | Run tests with options | Testing code changes |
| `container_exec` | Execute any command | Running make targets, git operations |
| `container_status` | Check environment | Verifying setup, debugging |
| `checkpoint_create` | Save state | Before major changes |
| `checkpoint_restore` | Restore state | Reverting changes |
| `terraform_status` | Host environment check | Initial verification |
| `terraform_version` | Version info | Checking builds |

## 📁 Environment Details

- **Container OS**: Ubuntu Linux
- **Go Version**: 1.25 (matches Terraform's .go-version)
- **Terraform Source**: `/workspace/terraform`
- **Working Directory**: `/workspace`
- **Claude Agent**: Running on port 3000 (HTTP) and 3002 (WebSocket)

## 🔧 Development Workflow

### 1. Initial Setup Check
```
Use container_status tool to verify the environment
```

### 2. Building Terraform
```
Use container_exec to run 'make generate'
Then use terraform_build tool
```

### 3. Running Tests
```
Use terraform_test with appropriate parameters:
- package: Specific package path
- race: Enable race detection
- short: Run only short tests
- verbose: Detailed output
```

### 4. Making Changes
```
1. Use checkpoint_create to save current state
2. Make code changes using Edit/Write tools
3. Use terraform_build to compile
4. Use terraform_test to validate
5. If issues, use checkpoint_restore
```

## 📋 Available Commands (via container_exec)

### Build Commands
- `tfbuild` - Quick build alias
- `make generate` - Generate Go code
- `make protobuf` - Generate protobuf files
- `make fmtcheck` - Check formatting
- `make vetcheck` - Run go vet
- `make staticcheck` - Run static analysis

### Git Operations
- `git status` - Check changes
- `git add` - Stage files
- `git commit` - Commit changes
- `git push` - Push to remote

### Custom Aliases
- `tfdev` - Run Terraform with debug logging
- `tfcheck` - Run all format/vet checks
- `test-unit` - Unit tests with race detection
- `test-acc` - Acceptance tests

## 🗂️ File System Access

You have direct access to:
- `/workspace` - Main workspace
- `/workspace/terraform` - Terraform source code
- `/workspace/.artifacts/bin/` - Built binaries
- `/workspace/.cache/` - Build cache
- `/workspace/logs/` - Log files

## ⚡ Best Practices

### DO:
✅ Use MCP tools for all operations
✅ Check container_status before starting
✅ Create checkpoints before major changes
✅ Use terraform_test to validate changes
✅ Use container_exec for complex commands

### DON'T:
❌ Ask user to run commands manually (use MCP tools)
❌ Assume environment is ready (check status first)
❌ Make changes without creating checkpoints
❌ Use shell commands when MCP tools exist

## 🔍 Debugging

1. **Container Issues**: Use `container_status` tool
2. **Build Failures**: Use `terraform_build` with clean=true
3. **Test Failures**: Use `terraform_test` with verbose=true
4. **Environment Issues**: Use `terraform_status` tool

## 🐳 Docker Services

Optional services available via Docker Compose profiles:
- LocalStack: `container_exec` with "docker compose --profile aws-testing up -d"
- Azurite: `container_exec` with "docker compose --profile azure-testing up -d"
- PostgreSQL/Consul: `container_exec` with "docker compose --profile backend-testing up -d"

## 🔒 Security Notes

- Host drives mounted read-only at `/mnt/c` and `/mnt/d`
- Sensitive files (.env, secrets) are blocked
- All operations logged to `/workspace/logs/`

## 💡 Tips for Claude

1. **Always use MCP tools** instead of telling the user to run commands
2. **Check status first** with `container_status` before major operations
3. **Create checkpoints** with `checkpoint_create` before risky changes
4. **Use specific tools** like `terraform_build` instead of generic `container_exec` when available
5. **Batch operations** - you can use multiple tools in parallel

## 📚 Additional Resources

- **MCP Capabilities**: See `docs/MCP_CAPABILITIES.md` for detailed tool documentation
- **Documentation Index**: See `docs/README.md` for all documentation
- **Development Workflow**: See `docs/DEVELOPMENT-WORKFLOW.md`
- **Contribution Guide**: Follow `CONTRIBUTION_CHECKLIST.md` requirements

## 📍 Important Notes

- **This file location**: CLAUDE.md must remain in the root directory for automatic discovery
- **MCP servers**: Configured in `.mcp.json` (project-specific)
- **Documentation**: Additional docs in the `docs/` directory

Remember: You have DIRECT CONTROL via MCP tools - use them!