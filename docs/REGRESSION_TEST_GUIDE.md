# Full Regression Test Guide for AI Agents

This document provides a comprehensive regression test procedure for the Terraform DevContainer environment. AI agents should follow this guide to ensure the environment is fully functional after any changes.

## Prerequisites

Before running regression tests, ensure:
- Docker Desktop is running
- You're in the correct directory (`C:\repos\dev-env-terraform` or `/workspace`)
- Both repositories exist: `dev-env-terraform` and `terraform` (fork)

## CRITICAL TESTING GAPS TO ADDRESS

### Container Rebuild Testing
**GAP IDENTIFIED**: The regression tests were not testing actual container rebuild process.
- Must test `initializeCommand` execution with Windows cmd.exe
- Must test that scripts work when called from VS Code's process
- Must verify no syntax errors in cross-platform commands

### Testing Container Rebuild
```bash
# Test initializeCommand as Windows VS Code would run it
cd C:/repos/dev-env-terraform
cmd.exe /c bash .devcontainer/scripts/init-host.sh

# Expected: Should run without syntax errors
# Common failure: "[ was unexpected at this time" means bash syntax in cmd.exe
```

## Test Execution Order

Tests should be executed in this specific order as some tests depend on others:

## 1. Container Health Check

### 1.1 Check Container Status
```bash
# Check if container is running
docker ps --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}" | grep devcontainer

# Expected output: Container running with ports 3000 and 3002 exposed
```

### 1.2 Start Container if Needed
```bash
cd C:/repos/dev-env-terraform
docker compose -f .devcontainer/docker-compose.yml up -d

# Verify startup
docker logs devcontainer-terraform-dev-1 --tail 20
```

### 1.3 Verify Claude Agent
```bash
# Test HTTP endpoint
curl -s http://localhost:3000/health | jq .status

# Expected: "healthy"

# Test WebSocket endpoint
curl -s http://localhost:3002/socket.io/ | head -1

# Expected: Some response (not 404)
```

**Pass Criteria**: Container running, ports accessible, Claude Agent healthy

## 2. MCP Server Verification

### 2.1 Check MCP Configuration
```bash
# Verify .mcp.json exists in dev-env-terraform
ls -la C:/repos/dev-env-terraform/.mcp.json

# Check MCP servers (from dev-env-terraform directory)
cd C:/repos/dev-env-terraform
claude mcp list

# Expected: Shows configured servers (may need Claude Code restart)
```

### 2.2 Test MCP Server Files
```bash
# Verify terraform-helper exists and is valid
node -e "console.log('Testing terraform-helper...')" && \
cd C:/repos/dev-env-terraform/.devcontainer/mcp-servers && \
echo '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{}}' | node terraform-helper.js 2>&1 | head -2

# Expected: "Terraform Helper MCP server running" and valid JSON response
```

**Pass Criteria**: MCP configuration present, servers can initialize

## 3. Development Environment Tests

### 3.1 Go Environment
```bash
docker exec devcontainer-terraform-dev-1 bash -c "go version"
# Expected: go version go1.25.0 linux/amd64

docker exec devcontainer-terraform-dev-1 bash -c "echo \$GOPATH && echo \$GO111MODULE"
# Expected: /go and "on"
```

### 3.2 Terraform Binary
```bash
# Check if Terraform is built
docker exec devcontainer-terraform-dev-1 bash -c "ls -la /workspace/terraform/terraform"
# Expected: Executable file exists

# Test Terraform version
docker exec devcontainer-terraform-dev-1 bash -c "cd /workspace/terraform && ./terraform version"
# Expected: Terraform v1.14.0-dev or similar
```

### 3.3 Build System
```bash
# Test make commands
docker exec devcontainer-terraform-dev-1 bash -c "cd /workspace/terraform && make fmtcheck 2>&1 | head -5"
# Expected: Format check runs without errors

# Test code generation
docker exec devcontainer-terraform-dev-1 bash -c "cd /workspace/terraform && make generate 2>&1 | tail -2"
# Expected: Generation completes
```

**Pass Criteria**: Go 1.25 installed, Terraform built, make commands work

## 4. Git Configuration Tests

### 4.1 Repository Setup
```bash
# Check git remotes
docker exec devcontainer-terraform-dev-1 bash -c "cd /workspace/terraform && git remote -v"
# Expected:
# origin -> JosiahSiegel/terraform (or your fork)
# upstream -> hashicorp/terraform

# Check current branch
docker exec devcontainer-terraform-dev-1 bash -c "cd /workspace/terraform && git branch --show-current"
# Expected: main or your feature branch
```

### 4.2 Fork Cleanliness
```bash
# Check terraform fork is clean
cd C:/repos/terraform && git status --short
# Expected: No output (clean) or only untracked .claude/ directory

# Verify .claude is ignored
cd C:/repos/terraform && git check-ignore .claude/
# Expected: .claude/

# Check no helper files in fork
ls -la C:/repos/terraform | grep -E "prepare-pr|CONTRIBUTION|mcp|bridge"
# Expected: No matches
```

**Pass Criteria**: Git configured correctly, fork remains clean

## 5. Helper Scripts Validation

### 5.1 Helper Files Location
```bash
# Check helper scripts are in correct location
docker exec devcontainer-terraform-dev-1 bash -c "ls -la /workspace/terraform-helpers/"
# Expected files:
# - prepare-pr.sh
# - CONTRIBUTION_CHECKLIST.md
# - pull_request_template_helper.md
# - pre-commit
```

### 5.2 Script Functionality
```bash
# Test prepare-pr script
docker exec devcontainer-terraform-dev-1 bash -c \
  "cd /workspace/terraform && /workspace/terraform-helpers/prepare-pr.sh 2>&1 | head -5"
# Expected: Script runs (will fail on main branch - that's OK)

# Verify scripts don't modify terraform fork
docker exec devcontainer-terraform-dev-1 bash -c \
  "grep -l '/workspace/terraform/' /workspace/.devcontainer/scripts/*.sh | xargs -I {} basename {}"
# Check output for scripts that might modify fork
```

**Pass Criteria**: Helper scripts present and functional, don't modify fork

## 6. Testing Infrastructure

### 6.1 Run Basic Tests
```bash
# Run a simple test
docker exec devcontainer-terraform-dev-1 bash -c \
  "cd /workspace/terraform && go test ./version -v"
# Expected: PASS

# Test with race detection
docker exec devcontainer-terraform-dev-1 bash -c \
  "cd /workspace/terraform && go test -race ./version"
# Expected: ok
```

### 6.2 Check Test Services (Optional)
```bash
# Check if test services can be started
cd C:/repos/dev-env-terraform
docker compose -f .devcontainer/docker-compose.yml --profile aws-testing ps
# Expected: Shows available services
```

**Pass Criteria**: Tests run successfully

## 7. File System Integrity

### 7.1 Check Workspace Structure
```bash
# Verify workspace mounts
docker exec devcontainer-terraform-dev-1 bash -c "ls -la /workspace/ | grep -E 'terraform$|terraform-helpers'"
# Expected: Both directories present

# Check permissions
docker exec devcontainer-terraform-dev-1 bash -c "stat -c '%U:%G %a' /workspace/terraform"
# Expected: Appropriate read/write permissions
```

### 7.2 Verify No Cross-Contamination
```bash
# Ensure dev-env files don't leak to terraform
ls -la C:/repos/terraform | grep -E ".devcontainer|mcp-servers|setup.sh"
# Expected: No matches

# Ensure terraform fork files aren't in dev-env
ls -la C:/repos/dev-env-terraform | grep -E "^terraform$" | grep -v terraform-helpers
# Expected: No matches (except symlink if present)
```

**Pass Criteria**: Proper file system separation maintained

## 8. Documentation Consistency

### 8.1 Check Key Documentation Files
```bash
# Verify critical docs exist
ls -la C:/repos/dev-env-terraform/*.md | grep -E "README|CLAUDE|TERRAFORM_FORK_WORKFLOW"
# Expected: All three files present

# Check docs directory
ls -la C:/repos/dev-env-terraform/docs/*.md | wc -l
# Expected: Multiple documentation files
```

### 8.2 Verify No Documentation in Fork
```bash
# Check terraform fork has no dev documentation
ls -la C:/repos/terraform | grep -E "CLAUDE.md|MCP_|WORKFLOW"
# Expected: No matches
```

**Pass Criteria**: Documentation present in dev-env, absent from fork

## Quick Regression Test Script

Save this as `scripts/run-regression-test.sh` in dev-env-terraform:

```bash
#!/bin/bash
# Quick regression test runner

set -e
echo "🔍 Starting Regression Tests..."

# Colors for output
GREEN='\033[0;32m'
RED='\033[0;31m'
NC='\033[0m'

# Test counter
TESTS_PASSED=0
TESTS_FAILED=0

# Test function
run_test() {
    local test_name="$1"
    local test_cmd="$2"
    local expected="$3"
    
    echo -n "Testing $test_name... "
    if eval "$test_cmd" 2>/dev/null | grep -q "$expected" 2>/dev/null; then
        echo -e "${GREEN}✓${NC}"
        ((TESTS_PASSED++))
    else
        echo -e "${RED}✗${NC}"
        ((TESTS_FAILED++))
    fi
}

# Run tests
run_test "Container running" "docker ps" "devcontainer-terraform-dev"
run_test "Claude Agent health" "curl -s http://localhost:3000/health" "healthy"
run_test "Go version" "docker exec devcontainer-terraform-dev-1 go version" "go1.25"
run_test "Terraform binary" "docker exec devcontainer-terraform-dev-1 ls /workspace/terraform/terraform" "terraform"
run_test "Git remotes" "docker exec devcontainer-terraform-dev-1 bash -c 'cd /workspace/terraform && git remote'" "upstream"
run_test "Helper scripts" "docker exec devcontainer-terraform-dev-1 ls /workspace/terraform-helpers/" "prepare-pr"
run_test "Fork clean" "cd ../terraform && git status --short | wc -l" "0"

# Summary
echo ""
echo "========================================="
echo "Tests Passed: $TESTS_PASSED"
echo "Tests Failed: $TESTS_FAILED"

if [ $TESTS_FAILED -eq 0 ]; then
    echo -e "${GREEN}✅ ALL REGRESSION TESTS PASSED!${NC}"
    exit 0
else
    echo -e "${RED}❌ SOME TESTS FAILED - INVESTIGATE!${NC}"
    exit 1
fi
```

## Improvement Guidelines

When improving this regression test:

1. **Add New Tests**: Place them in the appropriate section
2. **Update Expected Values**: When versions change, update expected outputs
3. **Document Failures**: Add common failure modes and solutions
4. **Maintain Order**: Some tests depend on others - respect the sequence
5. **Keep It Fast**: Regression should complete in under 2 minutes
6. **Be Specific**: Use exact match patterns where possible

## Common Issues and Solutions

### Container Won't Start
```bash
# Clean restart
docker compose -f .devcontainer/docker-compose.yml down
docker compose -f .devcontainer/docker-compose.yml up -d --force-recreate
```

### MCP Servers Not Connecting
```bash
# Restart Claude Code from dev-env-terraform directory
cd C:/repos/dev-env-terraform
claude .
```

### Git Remote Issues
```bash
# Fix remotes
docker exec devcontainer-terraform-dev-1 bash -c "cd /workspace/terraform && \
  git remote add upstream https://github.com/hashicorp/terraform.git"
```

### Permission Errors
```bash
# Fix permissions
docker exec -u root devcontainer-terraform-dev-1 \
  chown -R vscode:vscode /workspace/terraform
```

## Success Criteria Summary

A successful regression test means:
- ✅ Container healthy and accessible
- ✅ Development tools installed and working
- ✅ Terraform builds and runs
- ✅ Helper scripts available but isolated
- ✅ Git properly configured
- ✅ Fork remains pristine
- ✅ Documentation complete and accurate
- ✅ No cross-contamination between repositories

## When to Run Regression Tests

Run full regression after:
- Container rebuild
- DevContainer configuration changes
- Script modifications
- Git workflow changes
- Major dependency updates
- Before submitting PRs
- After cloning fresh repositories

## Continuous Improvement

This regression test should evolve. When you find new issues:
1. Add a test case for it
2. Document the expected behavior
3. Add the fix to common issues
4. Update this guide

Remember: The goal is to maintain a **pristine terraform fork** while having all development tools readily available!