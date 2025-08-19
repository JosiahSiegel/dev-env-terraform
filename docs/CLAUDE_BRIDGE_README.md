# Claude DevContainer Bridge

## Overview

The Claude DevContainer Bridge provides **automatic, seamless integration** between Claude Code running on your host machine and the Terraform development container. This enables Claude to execute commands, build Terraform, run tests, and manage development state directly within the container environment.

## 🎯 Automatic Setup

The setup is now **mostly automatic**:

1. **Container Side** (Automatic)
   - Claude Agent starts automatically when container starts
   - Runs on ports 3000 (HTTP) and 3002 (WebSocket - changed from 3001 to avoid conflicts)
   - Health checks ensure it's always running
   - Logs available at `/workspace/logs/claude-agent.log`

2. **Host Side** (One-time setup)
   - You'll be prompted to install the MCP bridge on first run
   - Run the installer script when prompted
   - Restart Claude Code once after installation

## Components

### 1. Container Agent (`/opt/claude-agent`) - 🎆 AUTO-STARTS
- **Automatically starts** when container starts via docker-compose
- Runs on port 3000 (HTTP) and 3002 (WebSocket)
- Provides REST API for command execution and Terraform operations
- Manages checkpoints and state tracking
- Handles real-time output streaming
- Health checks ensure it's always running
- Built with Node.js 20.x and Express

### 2. MCP Bridge (`mcp-devcontainer-bridge`)
- Runs on the host machine as an MCP server
- Translates Claude Code tool calls to container API requests
- Provides structured responses back to Claude
- Handles connection management and error recovery

## Installation

### 🚀 Quick Install (Recommended)

When you rebuild the container, you'll see a prompt. Just run:

#### Windows (PowerShell):
```powershell
cd C:\repos\dev-env-terraform
.\scripts\install-claude-bridge.ps1
```

#### Linux/macOS:
```bash
cd /path/to/dev-env-terraform
./scripts/install-claude-bridge.sh
```

That's it! The installer handles everything automatically.

### Manual Installation (If Needed)

1. **The container starts the agent automatically:**
   ```bash
   # Just rebuild the container - agent starts automatically
   docker-compose -f .devcontainer/docker-compose.yml up -d --build
   ```

2. **Install the MCP bridge on your host:**
   ```bash
   cd mcp-devcontainer-bridge
   npm install
   ```

3. **Configure Claude MCP:**
   
   Windows: Edit `%APPDATA%\claude-mcp\claude_config.json`
   Linux: Edit `~/.config/claude-mcp/claude_config.json`
   macOS: Edit `~/Library/Application Support/claude-mcp/claude_config.json`
   
   Add:
   ```json
   {
     "mcpServers": {
       "devcontainer-bridge": {
         "command": "node",
         "args": ["C:/repos/dev-env-terraform/mcp-devcontainer-bridge/index.js"],
         "env": {
           "CONTAINER_API": "http://localhost:3000"
         }
       }
     }
   }
   ```

4. **Restart Claude Code** to load the new MCP server.

## Usage

### Available Tools in Claude Code

Once installed, you can use these tools in Claude Code:

#### Execute Commands
```
Use the container_exec tool to run "ls -la /workspace/terraform"
```

#### Build Terraform
```
Use the terraform_build tool to build Terraform
Use the terraform_build tool with clean=true to do a clean build
```

#### Run Tests
```
Use the terraform_test tool with quick=true to run quick tests
Use the terraform_test tool with pattern="TestContext" to run specific tests
Use the terraform_test tool with race=true to run race detection
```

#### Check Status
```
Use the container_status tool to check the container status
```

#### Manage Checkpoints
```
Use the checkpoint_create tool with name="before-changes" to save state
Use the checkpoint_list tool to see all checkpoints
Use the checkpoint_restore tool with id=0 to restore a checkpoint
```

### Example Claude Session

```claude
User: Build Terraform and run the tests