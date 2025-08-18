# Welcome to Terraform Development Environment! 🚀

## Environment Ready!
✅ **Go 1.25** - Matches official Terraform requirement
✅ **Delve v1.25.1** - Debugger configured
✅ **All tools installed** - protoc, Go tools, cloud CLIs
✅ **Windows compatible** - Filesystem issues auto-handled

## Quick Start Commands

### Build Terraform
```bash
tfbuild         # Quick build (preserves your directory)
tfinstall       # Install to GOPATH/bin
tfdebug         # Build with debug symbols
```

### Run Tests
```bash
tftest-quick    # 2 minutes - best for quick iteration
tftest          # 10 minutes - recommended standard
tftest-full     # 30+ minutes - complete test suite
tftest-race     # Race detection - required for PRs
```

### Code Quality
```bash
tfcheck         # Run format + vet checks
tffmt           # Check formatting only
tfvet           # Run go vet only
tfstatic        # Static analysis
```

### Navigation
```bash
cdtf            # Go to Terraform source
cdws            # Go to workspace root
cddev           # Go to DevContainer config
```

## Development Workflow

1. **Build**: `tfbuild`
2. **Test quickly**: `tftest-quick`
3. **Check quality**: `tfcheck`
4. **Test thoroughly**: `tftest`
5. **Prepare PR**: `pr-prepare`

## Debugging (VS Code)

Press **F5** and select:
- **Debug Terraform Version** - Simple test (start here!)
- **Debug Terraform Plan** - Debug plan command
- **Debug Terraform Apply** - Debug apply command
- **Run selected test** - Debug specific test

Set breakpoints with **F9**, step with **F10/F11**

## Windows Users

The environment automatically:
- Detects Windows filesystems (9p, cifs, drvfs)
- Skips permission-based tests
- Handles line ending conversions
- Shows helpful warnings when tests are skipped

## PR Contribution

```bash
# Complete PR preparation
pr-prepare

# Or run individually:
make fmtcheck
make importscheck
make vetcheck
make staticcheck
make copyright
tftest-race
```

## Available Services (Optional)

Start with Docker Compose profiles:
- **LocalStack**: `--profile aws-testing`
- **Azurite**: `--profile azure-testing`
- **PostgreSQL & Consul**: `--profile backend-testing`
- **MinIO**: `--profile storage-testing`

## Help & Documentation

```bash
tfhelp          # Show all available commands
```

📚 **Key Documentation**:
- `/workspace/CLAUDE.md` - Full command reference
- `/workspace/docs/DEVELOPMENT-WORKFLOW.md` - Official workflow
- `/workspace/README.md` - Complete setup guide

## Recent Updates (v1.10.x alignment)

- ✨ Go updated to 1.25
- ✨ Delve updated to v1.25.1
- ✨ All tf* commands preserve working directory
- ✨ Windows filesystem issues auto-handled
- ✨ GitHub Actions optimized with container registry
- ✨ Debug configurations simplified

## Tips for Success

1. **Start small**: Use `tftest-quick` for fast feedback
2. **Debug simple**: Try "Debug Terraform Version" first
3. **Check early**: Run `tfcheck` before committing
4. **Use shortcuts**: `tfbuild` instead of `go build`
5. **Stay in place**: All tf* commands preserve your directory

---
**Happy coding!** 🎉 Type `tfhelp` anytime for command reference.