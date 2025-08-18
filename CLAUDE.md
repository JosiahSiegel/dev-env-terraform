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
- `make generate` - Generate Go code
- `make protobuf` - Generate protobuf files
- `make fmtcheck` - Check formatting
- `make vetcheck` - Run go vet
- `make staticcheck` - Run static analysis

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
