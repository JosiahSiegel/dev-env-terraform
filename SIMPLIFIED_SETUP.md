# Simplified Terraform DevContainer Setup

## One-Command Setup

```bash
# Clone and start everything
git clone https://github.com/JosiahSiegel/dev-env-terraform.git
git clone https://github.com/hashicorp/terraform.git
cd dev-env-terraform
docker compose -f .devcontainer/docker-compose.yml up -d --build
```

## What Gets Installed Automatically

### Container Side (Automatic)
- ✅ Go 1.25 (matches Terraform requirements)
- ✅ All Terraform build tools
- ✅ Delve debugger v1.25.1
- ✅ Claude Agent (starts automatically on port 3000)
- ✅ VS Code server
- ✅ All required dependencies

### Host Side (One-time setup for Claude)
If using Claude Code:
```powershell
# Windows
powershell -ExecutionPolicy Bypass -File .\scripts\install-claude-bridge.ps1

# Linux/Mac
./scripts/install-claude-bridge.sh
```

## Testing Everything Works

### 1. Test Container is Running
```bash
docker ps | grep terraform-dev
curl http://localhost:3000/health
```

### 2. Test Terraform Build
```bash
docker exec -it dev-env-terraform_devcontainer-terraform-dev-1 bash
cd /workspace/terraform
go build -o terraform .
./terraform version
```

### 3. Test Make Commands
```bash
make fmtcheck
make vetcheck
make test
```

### 4. Test VS Code Integration
1. Open VS Code
2. Install "Dev Containers" extension
3. Open folder: `dev-env-terraform`
4. Click "Reopen in Container" when prompted
5. Press F5 to test debugging

### 5. Test Claude Integration
After installing bridge, in Claude Code:
```
Use the container_status tool
```

## Troubleshooting

### Container won't start
```bash
# Clean rebuild
docker compose -f .devcontainer/docker-compose.yml down -v
docker compose -f .devcontainer/docker-compose.yml up -d --build
```

### Claude Agent not responding
```bash
# Restart agent
docker exec dev-env-terraform_devcontainer-terraform-dev-1 \
  bash -c "pkill -f node || true; cd /opt/claude-agent && node server.js > /workspace/logs/claude-agent.log 2>&1 &"
```

### Permission errors
```bash
# Fix permissions
docker exec dev-env-terraform_devcontainer-terraform-dev-1 \
  sudo chown -R vscode:vscode /workspace
```

## Key Files

- `.devcontainer/Dockerfile` - Container definition
- `.devcontainer/docker-compose.yml` - Service configuration  
- `.devcontainer/devcontainer.json` - VS Code settings
- `.devcontainer/claude-agent/` - Claude integration
- `mcp-devcontainer-bridge/` - Host-side bridge

## Commands Reference

### Inside Container
- `tfbuild` - Build Terraform
- `tftest` - Run tests (10 min)
- `tftest-quick` - Quick tests (2 min)
- `tfcheck` - Run all checks
- `tfhelp` - Show all commands

### From Host
```bash
# Execute commands
docker exec dev-env-terraform_devcontainer-terraform-dev-1 <command>

# Get shell
docker exec -it dev-env-terraform_devcontainer-terraform-dev-1 bash
```

## That's It!

The setup is designed to be:
1. **Automatic** - Everything starts on container build
2. **Simple** - Minimal manual steps
3. **Complete** - All tools included
4. **Compatible** - Works with VS Code, Claude, and CLI