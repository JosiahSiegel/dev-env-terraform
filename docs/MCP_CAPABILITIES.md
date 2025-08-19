# MCP Server Capabilities for Terraform Development

This document describes all MCP (Model Context Protocol) server capabilities available in this DevContainer environment for Claude Code.

## Overview

When you open this project in Claude Code, two MCP servers automatically become available:

1. **devcontainer-bridge** - Provides full container control and Terraform-specific operations
2. **terraform-helper** - Offers host-side Terraform utilities and status checks

## Available MCP Tools

### devcontainer-bridge Tools

These tools allow Claude to control and interact with the DevContainer:

#### `container_exec`
Execute any command inside the DevContainer.
- **Usage**: Run build commands, tests, or any shell operation
- **Example**: "Use container_exec to run 'go test ./internal/terraform/...'"

#### `terraform_build`
Build Terraform from source with various options.
- **Parameters**:
  - `clean`: Clean build cache before building (optional)
  - `debug`: Build with debug symbols (optional)
  - `target`: Build target (default: terraform)
- **Example**: "Use terraform_build with debug=true to create a debuggable binary"

#### `terraform_test`
Run Terraform tests with flexible options.
- **Parameters**:
  - `package`: Package to test (default: ./...)
  - `pattern`: Test name pattern (optional)
  - `verbose`: Verbose output (optional)
  - `race`: Enable race detection (optional)
  - `short`: Run only short tests (optional)
  - `acceptance`: Run acceptance tests with TF_ACC=1 (optional)
- **Example**: "Use terraform_test to run tests for the terraform package with race detection"

#### `container_status`
Check the status of the DevContainer and development tools.
- **Returns**: Container health, tool versions, workspace status
- **Example**: "Use container_status to verify the environment is ready"

#### `checkpoint_create`
Save the current development state.
- **Parameters**:
  - `name`: Checkpoint name
  - `description`: Description of the checkpoint
- **Example**: "Use checkpoint_create to save the current state before making major changes"

#### `checkpoint_restore`
Restore a previously saved development state.
- **Parameters**:
  - `name`: Checkpoint name to restore
- **Example**: "Use checkpoint_restore to revert to a known good state"

#### `checkpoint_list`
List all available checkpoints.
- **Example**: "Use checkpoint_list to see all saved development states"

### terraform-helper Tools

These tools run on the host and provide Terraform environment information:

#### `terraform_status`
Check the overall Terraform development environment status.
- **Returns**: Source directory existence, binary status, Go installation
- **Example**: "Use terraform_status to verify the development environment"

#### `terraform_version`
Get Terraform version information.
- **Returns**: Version of built Terraform or system Terraform
- **Example**: "Use terraform_version to check the current Terraform version"

#### `go_version`
Check the installed Go version.
- **Returns**: Go version information
- **Example**: "Use go_version to verify Go installation"

#### `docker_status`
Check Docker and container status from the host.
- **Returns**: Running containers, Claude Agent status
- **Example**: "Use docker_status to check if the DevContainer is running"

## Usage Examples for Claude

### Building Terraform
```
"Use terraform_build to compile Terraform from source"
"Use container_exec to run 'make generate' then use terraform_build"
```

### Running Tests
```
"Use terraform_test with package='./internal/terraform' and race=true"
"Use container_exec to run the unit tests with coverage"
```

### Debugging Issues
```
"Use container_status to check if all tools are working"
"Use terraform_status to verify the environment setup"
```

### Managing Development State
```
"Use checkpoint_create with name='before-refactor' before making changes"
"Use checkpoint_list to see available checkpoints"
"Use checkpoint_restore to go back to the last working state"
```

## Best Practices for Claude

1. **Always check status first**: Use `container_status` or `terraform_status` to verify the environment before starting work.

2. **Use specific tools when available**: Prefer `terraform_build` over `container_exec` for building, as it provides better error handling.

3. **Create checkpoints**: Before major changes, use `checkpoint_create` to save state.

4. **Run tests frequently**: Use `terraform_test` with appropriate parameters to validate changes.

5. **Leverage parallel execution**: Claude can use multiple tools in parallel for efficiency.

## Integration with Development Workflow

The MCP servers integrate seamlessly with the Terraform development workflow:

1. **Build Pipeline**:
   - `container_exec` to run 'make generate'
   - `terraform_build` to compile
   - `terraform_version` to verify

2. **Test Pipeline**:
   - `terraform_test` for unit tests
   - `container_exec` for make targets
   - `container_status` to check results

3. **Debug Pipeline**:
   - `terraform_build` with debug=true
   - `container_exec` to set up debug environment
   - `checkpoint_create` to save debug state

## Troubleshooting

If MCP servers are not connecting:

1. Ensure Node.js is installed on the host
2. Run `./setup-mcp.sh` or `./setup-mcp.ps1` to install dependencies
3. Verify the container is running with `docker ps`
4. Check Claude Agent health: `curl http://localhost:3000/health`
5. Restart Claude Code after setup

## Technical Details

- **devcontainer-bridge**: Communicates with Claude Agent on port 3000
- **terraform-helper**: Runs directly on the host system
- **Configuration**: `.mcp.json` in the project root
- **Dependencies**: Managed via npm in respective directories

## For Developers

To extend MCP capabilities:

1. Edit server files:
   - `mcp-devcontainer-bridge/index.js` for container tools
   - `.devcontainer/mcp-servers/terraform-helper.js` for host tools

2. Add new tools following the MCP SDK pattern

3. Update this documentation

4. Test with: `echo '{"jsonrpc":"2.0","id":1,"method":"tools/list","params":{}}' | node [server.js]`