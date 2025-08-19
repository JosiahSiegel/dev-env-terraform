# Terraform Fork Workflow - IMPORTANT

## Core Principle
**The terraform fork at `C:\repos\terraform` must remain pristine for PR submissions to the official HashiCorp Terraform repository.**

## Directory Structure and Purpose

### 1. `C:\repos\terraform` - The Terraform Fork (PRISTINE)
- **Purpose**: Your fork of hashicorp/terraform for making PRs
- **What goes here**: ONLY changes intended for the official terraform repository
- **What NEVER goes here**:
  - Development tools or scripts
  - Helper files or documentation
  - Configuration files (.mcp.json, CLAUDE.md, etc.)
  - Build artifacts not intended for upstream
  - Any development environment specific files

### 2. `C:\repos\dev-env-terraform` - Development Environment
- **Purpose**: Contains all tools, scripts, and helpers for Terraform development
- **What goes here**:
  - DevContainer configuration
  - MCP servers for Claude Code integration
  - Helper scripts (prepare-pr.sh, etc.)
  - Development documentation
  - Test helpers and utilities
  - Any tooling to help with development

## Workflow for Contributing to Terraform

### Step 1: Setup Development Environment
```bash
# Clone both repositories
git clone https://github.com/JosiahSiegel/dev-env-terraform.git C:/repos/dev-env-terraform
git clone https://github.com/YourUsername/terraform.git C:/repos/terraform

# Setup MCP servers for Claude Code
cd C:/repos/dev-env-terraform
bash scripts/setup-mcp-bridge.sh

# Start the DevContainer
docker compose -f .devcontainer/docker-compose.yml up -d
```

### Step 2: Open Claude Code from dev-env-terraform
```bash
# IMPORTANT: Always open Claude Code from dev-env-terraform directory
cd C:/repos/dev-env-terraform
claude .
```
This ensures MCP servers load and you have access to container tools.

### Step 3: Make Changes to Terraform
- Work on your feature branch in the terraform fork
- Use the DevContainer tools to build and test
- Keep all changes focused on what will go upstream

### Step 4: Prepare Your PR
```bash
# Use helper script from dev environment (do not copy to terraform fork)
/workspace/terraform-helpers/prepare-pr.sh

# Or manually run checks:
cd /workspace/terraform
make fmtcheck
make importscheck
make vetcheck
make staticcheck
make copyright
go test ./...
```

### Step 5: Submit PR
```bash
# From terraform fork directory
cd /workspace/terraform
git push origin your-feature-branch
```
Then create PR on GitHub from your fork to hashicorp/terraform

## What Claude Code Can Do

When working in this environment, Claude Code has access to:

### MCP Tools (when opened from dev-env-terraform)
- `container_exec` - Execute commands in the DevContainer
- `terraform_build` - Build Terraform from source
- `terraform_test` - Run Terraform tests
- `container_status` - Check environment status
- `checkpoint_create/restore` - Save/restore development states

### Direct File Access
- Read/write to dev-env-terraform (development tools)
- Read/write to terraform fork (only for PR-intended changes)
- Execute builds and tests in the container

## Common Mistakes to Avoid

❌ **DON'T** copy .mcp.json to terraform fork
❌ **DON'T** add helper scripts to terraform fork  
❌ **DON'T** commit development files to terraform fork
❌ **DON'T** open Claude Code from terraform directory (MCP won't work)

✅ **DO** keep terraform fork clean for PRs
✅ **DO** use dev-env-terraform for all tooling
✅ **DO** open Claude Code from dev-env-terraform
✅ **DO** test thoroughly before pushing to fork

## Helper Files Location

All helper files are in `/workspace/terraform-helpers/` (inside container) or `C:\repos\dev-env-terraform\terraform-helpers\` (on host):

- `prepare-pr.sh` - Automated PR preparation
- `CONTRIBUTION_CHECKLIST.md` - Contribution guidelines
- `pull_request_template_helper.md` - PR template guide
- `pre-commit` - Optional git hook (copy manually if desired)

## Questions?

If something tries to modify the terraform fork inappropriately:
1. Check which script is doing it
2. Report it as an issue to dev-env-terraform
3. The terraform fork should only contain changes you intend to submit upstream