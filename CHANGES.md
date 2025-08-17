# DevContainer Changes Summary

## Recent Updates (2025-08-17)

### Go Version Upgrade to 1.24.5
- **Dockerfile**: 
  - Updated base image to `go:1.24-bullseye` which already includes Go 1.24.5
  - Removed redundant Go installation since base image has the correct version
  - Simplified build process by leveraging pre-installed Go
- **docker-compose.yml**: Removed unnecessary `GO_VERSION` build argument
- **CLAUDE.md**: Updated Go version references to 1.24.5
- **README.md**: Updated Go version to 1.24.5
- **claude-code-setup.sh**: 
  - Updated documented Go version to 1.24.5
  - Fixed read-only directory handling for mounted Claude configuration
- **Rationale**: Terraform upstream requires Go 1.24.5 with the new `tool` directive in go.mod

### Performance Optimizations for `make generate`
- **Added persistent cache volumes**:
  - `terraform-dev-workspace-cache` volume for `/workspace/.cache`
  - Configured `GOCACHE=/workspace/.cache/go-build` for better build caching
  - Created `/workspace/.cache/go-generate` for generated file caching
- **Parallel execution**: Set `GOMAXPROCS=4` for faster generation
- **docker-compose.yml**: Added workspace cache volume mount
- **post-create.sh**: Pre-creates cache directories with proper permissions

### Fixed Permission Issues
- **post-create.sh**: 
  - Creates all workspace directories with `sudo` and proper ownership
  - Sets ownership to `vscode:vscode` for all created directories
  - Pre-creates cache subdirectories to avoid permission errors
  - Uses recursive chown/chmod for proper permissions

### Git Configuration Fixes
- **Dockerfile**: Removed problematic Git symlink creation that caused "Too many levels of symbolic links" error
- **devcontainer.json**: Set `git.path` to `/usr/local/bin/git`
- **fix-git.sh**: Created script to ensure Git is available in container
- **post-start.sh**: Runs fix-git.sh to set up Git on container start

### MCP Configuration Handling
- **post-create.sh**: Fixed MCP configuration to not attempt creating symlinks in read-only mounted directories
- **docker-compose.yml**: Mounts MCP configuration as read-only from host
- **Recognition**: MCP configuration is now properly recognized at `/home/vscode/.config/claude-mcp`

### DevContainer Testing Documentation
- **CLAUDE.md**: Added comprehensive DevContainer testing section with:
  - Build instructions for different stages
  - Common issues and fixes
  - Testing procedures for future AI assistants
  - Detailed troubleshooting guide

### Volume Mounts and Paths
- **docker-compose.yml**: 
  - Fixed Terraform repository mount to use absolute path `C:/repos/terraform`
  - Added proper volume declarations for all persistent data
  - Configured environment variable `GOCACHE` for workspace cache

### File Consistency
- All Go version references updated to 1.24.5
- All cache paths consistently use `/workspace/.cache`
- Git configuration consistent between host and container
- MCP handling consistent across all scripts

## Files Modified
1. `.devcontainer/Dockerfile` - Go version, removed Git symlinks
2. `.devcontainer/devcontainer.json` - Git path configuration
3. `.devcontainer/docker-compose.yml` - Go version, cache volumes, paths
4. `.devcontainer/scripts/post-create.sh` - Permission fixes, cache setup
5. `.devcontainer/scripts/post-start.sh` - Git fix script execution
6. `.devcontainer/scripts/fix-git.sh` - New file for Git setup
7. `.devcontainer/claude-code-setup.sh` - Go version update
8. `CLAUDE.md` - DevContainer testing documentation
9. `README.md` - Go version update

## Testing Required
After these changes, rebuild the DevContainer:
1. In VS Code: "Dev Containers: Rebuild Container"
2. Or via command line: `docker-compose -f .devcontainer/docker-compose.yml up --build -d`

## Expected Improvements
- No more permission errors during post-create
- Faster `make generate` after initial cache population
- Git properly available in VS Code DevContainer
- MCP configuration properly recognized
- Consistent Go 1.24.5 environment matching Terraform requirements