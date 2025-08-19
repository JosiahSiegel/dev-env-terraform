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

## MCP Integration

This project includes two MCP (Model Context Protocol) servers that provide direct integration with the Terraform development environment:

1. **DevContainer Bridge** - Connects to the Claude Agent running in the container
2. **Terraform Helper** - Provides Terraform-specific assistance tools

The MCP servers are configured in `.mcp.json` in this repository. 

**Important**: Claude Code must be opened from the `C:\repos\dev-env-terraform` directory for the MCP servers to load. The terraform repository at `C:\repos\terraform` is kept clean for PR submissions to the official Terraform repository.

### Available MCP Tools

Use these tools instead of manual commands:

- `container_exec` - Execute commands in the container
- `terraform_build` - Build Terraform with custom options
- `terraform_test` - Run tests with specific parameters
- `container_status` - Check environment status
- `checkpoint_create` - Save development state
- `checkpoint_restore` - Restore saved state
- `terraform_status` - Check Terraform environment
- `terraform_version` - Get version information
- `go_version` - Check Go version
- `docker_status` - Check Docker and container status
