# Claude Code Setup for Terraform DevContainer

This development environment is configured to work seamlessly with Claude Code installed on your host machine.

## Prerequisites

- Claude Code installed on your host machine
- Docker Desktop with file sharing enabled
- VS Code with Dev Containers extension

## How It Works

The DevContainer mounts your host drives and Claude configuration:
- **Windows Host Drives**: `C:/` and `D:/` mounted at `/mnt/c` and `/mnt/d` (read-only)
- **Claude Configuration**: From `%USERPROFILE%/.claude`
- **MCP Servers**: From `%APPDATA%/claude-mcp` (includes GitHub and Context7)

## Quick Start

1. **Open the project in DevContainer**:
   ```bash
   code C:/repos/dev-env-terraform
   # Press F1 → Dev Containers: Reopen in Container
   ```

2. **Start Claude Code on your host** with workspace access:
   ```bash
   claude --add-dir C:/repos/terraform --add-dir C:/repos/dev-env-terraform
   ```

3. **Use Claude Code** with both host and container paths:
   ```
   # Container paths for container operations
   > Build Terraform at /workspace/terraform
   > Run tests in /workspace/terraform/internal/terraform
   
   # Host paths for host operations
   > Open C:/repos/terraform/main.go in VS Code
   
   # Mounted paths for reference
   > Review /mnt/c/repos/other-project/example.tf
   ```

## MCP Servers

Your MCP servers are automatically available:
- **GitHub MCP**: For PR management, issue tracking, and repository operations
- **Context7 MCP**: For retrieving up-to-date documentation

The configuration is mounted from your host at `/home/vscode/.config/claude-mcp`.

## File Access Patterns

### Container Operations (Read/Write)
```bash
/workspace/terraform/           # Terraform source code
/workspace/.artifacts/bin/     # Build outputs
/workspace/.tasks/            # Task cache
/workspace/.local/            # Local development tools
/workspace/.devcontainer/      # DevContainer config
```

### Host Reference (Read-Only)
```bash
/mnt/c/repos/                  # C: drive repositories
/mnt/d/                        # D: drive
```

## VS Code Integration

### Claude Code Tasks
Access via `F1` → `Tasks: Run Task`:
- **Claude Code: Check Status** - Verify integration status
- **Claude Code: Show Connection Info** - Display connection details
- **Claude Code: Setup Integration** - Run setup script

### Helper Commands
Inside the container terminal:
```bash
claude-status    # Check Claude Code integration status
claude-connect   # Get connection instructions
tfhelp          # Show Terraform development commands
```

## Security

- Host drives are mounted **read-only** to prevent accidental modifications
- Container runs as non-root user (`vscode`)
- Sensitive files are blocked by Claude Code settings
- MCP servers use your host credentials

## Troubleshooting

### Claude Code can't access files
- Ensure DevContainer is running: `docker ps | grep terraform-dev`
- Verify mounts: `ls /mnt/c` should show your C: drive
- Check Claude was started with `--add-dir` flags

### Permission denied errors
- Host drives are read-only by design
- Use `/workspace` for all write operations
- Files should be owned by `vscode` user

### MCP servers not working
- Ensure MCP is configured on your host
- Check mount: `ls /home/vscode/.config/claude-mcp`
- Verify GitHub token is set in host MCP config

## Best Practices

1. **Start Claude on host**: Keep Claude Code on your host for easier management
2. **Use correct paths**: Container paths for container ops, host paths for host ops
3. **Work in /workspace**: All edits should be in the workspace directory
4. **Leverage MCP**: Use GitHub MCP for PR operations, Context7 for docs
5. **Check tfhelp**: Use the terraform-specific aliases and commands

## Example Session

```bash
# From your host terminal
claude --add-dir C:/repos/terraform --add-dir C:/repos/dev-env-terraform

# In Claude Code
> Build Terraform in /workspace/terraform
> Run TestContextPlan in /workspace/terraform/internal/terraform
> Create a PR using GitHub MCP for the changes
> Get React documentation using Context7 MCP
```

This setup ensures Claude Code can seamlessly work with your Terraform development while maintaining security and proper separation of concerns.