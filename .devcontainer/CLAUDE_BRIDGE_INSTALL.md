# Claude MCP Bridge Installation Required

The DevContainer is ready, but the Claude MCP Bridge needs to be installed on your host machine for full integration.

**Note:** The Claude Agent now starts automatically on container startup (ports 3000 HTTP, 3002 WebSocket).

## Quick Install

### Windows (PowerShell as Administrator):
```powershell
cd C:\repos\dev-env-terraform
.\scripts\install-claude-bridge.ps1
```

### Linux/macOS:
```bash
cd /path/to/dev-env-terraform
./scripts/install-claude-bridge.sh
```

## What This Enables

Once installed, Claude Code will have these tools available:
- `container_exec` - Execute any command in the container
- `terraform_build` - Build Terraform with options
- `terraform_test` - Run tests with patterns and options
- `container_status` - Check container and tools status
- `checkpoint_create` - Save development state
- `checkpoint_restore` - Restore to previous state

## After Installation

1. Restart Claude Code to load the new MCP server
2. The tools will be automatically available
3. You can verify with: "Use the container_status tool"
4. The Claude Agent is already running automatically in the container

## Manual Installation

If the automatic installer doesn't work, see: [docs/CLAUDE_BRIDGE_README.md](docs/CLAUDE_BRIDGE_README.md)
