# AI Assistant Context - Terraform DevContainer

## Project Overview
This is a development container environment for contributing to HashiCorp Terraform Core, fully aligned with the official Terraform repository requirements as of v1.10.x.

## Current State (Updated: 2025-08-18)

### Environment Specifications
- **Base Image**: golang:1.25-bookworm
- **Go Version**: 1.25 (matches Terraform's .go-version)
- **Delve Debugger**: v1.25.1 (Go 1.25 compatible)
- **Container OS**: Debian Bookworm
- **Architecture**: linux/amd64

## Workspace Structure
```
/workspace/
├── .devcontainer/       # Development environment configuration (this repo)
├── terraform/          # Target repository (Terraform source)
├── terraform-test/     # Debug test directory with null provider
├── .tasks/            # Task cache (Turborepo pattern)
├── .artifacts/        # Build outputs
├── .local/            # Local development tools
└── .workspace.json    # Workspace configuration
```

## Key Features Implemented

### 1. Full Terraform Build Environment
- All official Makefile targets work
- Go 1.25 with proper module support
- Delve v1.25.1 for debugging
- Protocol buffer compiler included

### 2. Windows Filesystem Compatibility
- Auto-detects Windows mounts (9p, cifs, drvfs)
- Skips permission-based tests automatically
- Handles chmod operations gracefully
- Line ending conversion handled by Git

### 3. VS Code Integration
- **9 Debug Configurations**: Version, Plan, Apply, Init, Tests
- **Tasks**: Build, Test, Check, PR Ready
- **Auto-initialization**: terraform-test directory for debugging
- **Breakpoint support**: Full Delve integration

### 4. GitHub Actions CI/CD
- **terraform-alignment.yml**: Monitors Go version changes
- **validate-devcontainer.yml**: Validates build and tests
- **cleanup-packages.yml**: Manages registry (keeps 5 versions)
- **Container Registry**: ghcr.io with automatic cleanup

### 5. Command Preservation
All tf* commands run in subshells to preserve working directory:
```bash
tfbuild         # Build Terraform
tftest          # Run tests (10m, skips Windows issues)
tftest-quick    # Quick tests (2m)
tftest-full     # Complete suite (30m+)
tfcheck         # Run quality checks
tfgen           # Code generation
tfproto         # Protocol buffers
```

## Development Commands

### Quick Actions (Preserve Directory)
```bash
tfbuild         # Build Terraform
tfinstall       # Install to GOPATH
tfdebug         # Build with debug symbols
tftest-quick    # 2-minute test
tftest          # 10-minute test (recommended)
tftest-full     # 30+ minute full suite
tftest-race     # Race detection (required for PRs)
tfcheck         # Format + vet checks
tffmt           # Just formatting
tfvet           # Just vet
tfstatic        # Static analysis
tfgen           # Generate code
tfproto         # Generate protobufs
```

### Navigation
```bash
cdtf            # Go to Terraform source
cdws            # Go to workspace root
cddev           # Go to DevContainer config
```

### PR Preparation
```bash
pr-prepare      # Complete PR workflow
pr-checks       # Run all checks
pr-test         # Run required tests
pr-sync         # Sync with upstream
```

## Git Workflow
- **Origin**: Your fork (e.g., JosiahSiegel/terraform)
- **Upstream**: Official repo (hashicorp/terraform)
- **Pattern**: Fork → Feature Branch → PR to Upstream

## Recent Fixes and Updates

1. **Go 1.25 Update** (2025-08-18)
   - Updated from Go 1.24.5 to 1.25
   - Matches official Terraform requirement

2. **Delve v1.25.1** (2025-08-18)
   - Updated from v1.24.0 for Go 1.25 compatibility
   - Fixes "Delve too old" error

3. **Working Directory Preservation** (2025-08-18)
   - All tf* commands now use subshells
   - User stays in current directory after commands

4. **GitHub Actions Fixes** (2025-08-18)
   - Fixed go.mod not found error
   - Fixed tar permission issues
   - Optimized with container registry

5. **Windows Compatibility** (2025-08-18)
   - Auto-detection of Windows filesystems
   - Test skipping for permission issues
   - Proper handling in tftest commands

6. **Container Registry** (2025-08-18)
   - Images published to ghcr.io
   - Automatic cleanup (keeps 5 versions)
   - Faster than cache-only approach

## Known Issues and Workarounds

1. **Windows Filesystem Tests**
   - **Issue**: chmod doesn't work on Windows mounts
   - **Solution**: Tests automatically skipped

2. **Debug Initialization**
   - **Issue**: terraform-test needs init
   - **Solution**: Auto-initialized on first debug

3. **Make Command Timeouts**
   - **Issue**: Some make commands timeout
   - **Solution**: Increased to 120s in CI

4. **Container Registry Space**
   - **Issue**: Images accumulate
   - **Solution**: Auto-cleanup keeps 5 versions

## Testing Strategy

### Test Levels
1. **tftest-quick** (2 minutes) - Core tests only, fastest feedback
2. **tftest** (10 minutes) - Standard tests, recommended default
3. **tftest-full** (30+ minutes) - Complete test suite
4. **tftest-race** - Race detection, required for PRs

### Windows Handling
- Automatically detects Windows mounts
- Skips TestFileExists and similar tests
- Shows warning message when skipping

## Performance Optimizations

1. **Build Caching**
   - Go module cache in Docker volume
   - Build artifacts in .artifacts/
   - Task caching in .tasks/

2. **Docker Optimizations**
   - Layer caching enabled
   - Registry-based sharing in CI
   - mode=min for cache exports

3. **Test Optimizations**
   - Multiple test speeds available
   - Parallel test execution
   - Smart test skipping on Windows

## Integration Points

### Claude Code
- Full support via mounted drives
- MCP servers configured
- Access to /mnt/c and /mnt/d

### VS Code
- Tasks configured
- Debug configurations ready
- Extensions recommended

### GitHub
- Actions workflows active
- Container registry integrated
- Alignment monitoring enabled

### MCP Servers
- GitHub MCP for repo operations
- Context7 for documentation
- Terraform Helper for local ops

## Security Considerations

1. **No Secrets in Code** - Never commit credentials
2. **Git Safe Directory** - Configured for /workspace
3. **Non-root User** - Runs as vscode user
4. **Read-only Mounts** - Host drives mounted RO
5. **Scoped Tokens** - GitHub token properly scoped

## For AI Assistants

### Common User Requests and Solutions

1. **"Build Terraform"**
   ```bash
   tfbuild
   ```

2. **"Run tests"**
   ```bash
   tftest-quick  # For quick feedback
   tftest        # For standard testing
   ```

3. **"Debug not working"**
   - Check Delve version: Should be v1.25.1
   - Try "Debug Terraform Version" first
   - Rebuild container if needed

4. **"Tests failing with permission errors"**
   - Normal on Windows filesystems
   - Tests auto-skip permission checks
   - Use tftest commands (handles automatically)

5. **"Prepare for PR"**
   ```bash
   pr-prepare  # Or manually:
   tfcheck
   tftest-race
   ```

### Key File Locations
- **Terraform source**: `/workspace/terraform`
- **Test directory**: `/workspace/terraform-test`
- **Aliases**: `/workspace/.devcontainer/scripts/terraform-aliases.sh`
- **VS Code config**: `/workspace/.vscode/`
- **Workflows**: `/workspace/.devcontainer/.github/workflows/`

### Version Alignment Checklist
Always verify these match official Terraform:
- [ ] Go version in Dockerfile (currently 1.25)
- [ ] Delve version (currently v1.25.1)
- [ ] Makefile targets in terraform repo
- [ ] Requirements in CONTRIBUTION_CHECKLIST.md

### Debugging Quick Start
1. Press F5 in VS Code
2. Select "Debug Terraform Version" (simplest)
3. Set breakpoints with F9
4. Step through with F10/F11

### Best Practices
1. **Use tf* commands** - They preserve directory
2. **Start with tftest-quick** - 2-minute feedback
3. **Check before push** - Run tfcheck minimum
4. **Debug simple first** - Use version command
5. **Read CLAUDE.md** - Full command reference

## Next Possible Improvements
1. Add Terraform provider development support
2. Implement automated PR creation workflow
3. Add performance profiling tools
4. Create interactive tutorial system
5. Add multi-version Terraform testing
6. Integrate terraform-ls language server
7. Add pre-commit hooks
8. Create test coverage reporting