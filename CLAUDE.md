# CLAUDE.md - DevContainer Environment

This is a Terraform development environment running in a Docker container.

## Environment Details

- **Container OS**: Ubuntu Linux
- **Go Version**: 1.24.5
- **Terraform Source**: /workspace/terraform
- **Host Drives**: Mounted at /mnt/c and /mnt/d (read-only)
- **Working Directory**: /workspace

## Available Tools

- Go compiler and tools
- Terraform (built from source)
- Protocol Buffer compiler (protoc)
- Cloud CLIs: AWS, Azure, GCP
- HashiCorp tools: Vault, Consul, Packer, Nomad
- Docker (via Docker-in-Docker)

## Development Commands

### Build Commands
- `tfbuild` - Build Terraform from source
- `tfgen` or `fast-generate` - Optimized Go code generation (5-10x faster)
- `make generate` - Standard Go code generation (slower)
- `make protobuf` - Generate protobuf files
- `make fmtcheck` - Check formatting
- `make vetcheck` - Run go vet
- `make staticcheck` - Run static analysis

### Go Generate Performance Optimizations (NEW)
Advanced optimizations based on Context7 Go Optimization Guide:
- **Intelligent Caching**: Checksums source files to skip unnecessary regeneration
- **Parallel Execution**: Uses GOMAXPROCS=8 for maximum parallelization
- **Memory Tuning**: GOMEMLIMIT=4GiB and GOGC=200 for optimal GC behavior
- **Module Pre-warming**: Pre-downloads modules to speed up builds
- **Phased Generation**: Splits work into protocol buffers, go generate, and make phases
- **File Caching**: Caches generated files for instant restoration

Performance improvements:
- First run: ~2-3 minutes (builds caches)
- Subsequent runs (no changes): ~5-10 seconds (uses cache)
- With minor changes: ~30-60 seconds (incremental generation)

### Test Commands
- `go test ./...` - Run all tests
- `go test -run TestName ./...` - Run specific test
- `TF_ACC=1 go test ./...` - Run acceptance tests
- `test-unit` - Run unit tests with race detection
- `test-acc` - Run acceptance tests

### Debugging
- VS Code debugger is configured with launch.json
- Use F5 to start debugging
- Multiple debug configurations available

## File Access

Claude Code has access to:
- `/workspace` - Main workspace directory
- `/workspace/terraform` - Terraform source code
- `/mnt/c` - Windows C: drive (read-only)
- `/mnt/d` - Windows D: drive (read-only)

## Security Notes

- Sensitive files (.env, secrets) are blocked by default
- Destructive commands require confirmation
- Host drives are mounted read-only for safety

## Testing Services

Optional services can be started with Docker Compose:
- LocalStack: `--profile aws-testing`
- Azurite: `--profile azure-testing`
- PostgreSQL/Consul: `--profile backend-testing`
- MinIO: `--profile storage-testing`
