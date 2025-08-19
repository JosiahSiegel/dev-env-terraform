#!/bin/bash
# Full Regression Test for Terraform DevContainer Environment
# Run this to verify everything is working after changes

# Don't exit on error - we want to see all test results
# set -e

# Colors for output
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Test counters
TESTS_PASSED=0
TESTS_FAILED=0
TESTS_SKIPPED=0

# Test results array
declare -a FAILED_TESTS

echo -e "${BLUE}═══════════════════════════════════════════════════════════════${NC}"
echo -e "${BLUE}        🔍 Terraform DevContainer Regression Test Suite${NC}"
echo -e "${BLUE}═══════════════════════════════════════════════════════════════${NC}"
echo ""

# Test function with better error handling
run_test() {
    local test_name="$1"
    local test_cmd="$2"
    local expected="$3"
    local required="${4:-true}"  # Optional parameter, default true
    
    printf "%-50s" "$test_name"
    
    # Run the test and capture output
    local output
    local exit_code
    output=$(eval "$test_cmd" 2>&1) || exit_code=$?
    
    if [ -n "$expected" ]; then
        # Check for expected string in output
        if echo "$output" | grep -q "$expected" 2>/dev/null; then
            echo -e "${GREEN}✓ PASS${NC}"
            ((TESTS_PASSED++))
            return 0
        fi
    else
        # Just check command succeeded
        if [ "${exit_code:-0}" -eq 0 ]; then
            echo -e "${GREEN}✓ PASS${NC}"
            ((TESTS_PASSED++))
            return 0
        fi
    fi
    
    # Test failed
    if [ "$required" = "false" ]; then
        echo -e "${YELLOW}⚠ SKIP${NC} (optional)"
        ((TESTS_SKIPPED++))
    else
        echo -e "${RED}✗ FAIL${NC}"
        ((TESTS_FAILED++))
        FAILED_TESTS+=("$test_name")
    fi
    return 1
}

# Section header
print_section() {
    echo ""
    echo -e "${BLUE}▶ $1${NC}"
    echo "───────────────────────────────────────────────────────────────"
}

# 0. PRE-CONTAINER TESTS (Test what VS Code runs)
print_section "0. Pre-Container Initialization Tests"

run_test "initializeCommand works" \
    "bash .devcontainer/scripts/init-host.sh 2>&1" \
    "MCP servers ready"

# Get the container name dynamically
CONTAINER_NAME=$(docker ps --format '{{.Names}}' | grep -E 'terraform-dev|devcontainer' | head -1)
if [ -z "$CONTAINER_NAME" ]; then
    echo -e "${RED}ERROR: No DevContainer found running${NC}"
    echo "Please start the container first: docker compose -f .devcontainer/docker-compose.yml up -d"
    exit 1
fi
echo "Found container: $CONTAINER_NAME"

# 1. CONTAINER TESTS
print_section "1. Container & Claude Agent Tests"

run_test "Docker daemon running" \
    "docker version --format '{{.Server.Version}}'" \
    ""

run_test "DevContainer running" \
    "docker ps --format '{{.Names}}' | grep -E 'terraform-dev|devcontainer'" \
    "$CONTAINER_NAME"

run_test "Claude Agent HTTP (port 3000)" \
    "curl -s http://localhost:3000/health" \
    "healthy"

run_test "Claude Agent WebSocket (port 3002)" \
    "curl -s -o /dev/null -w '%{http_code}' http://localhost:3002/socket.io/" \
    "" \
    "false"  # Optional test

# 2. DEVELOPMENT ENVIRONMENT
print_section "2. Development Environment Tests"

run_test "Go version 1.25" \
    "docker exec $CONTAINER_NAME go version 2>/dev/null" \
    "go1.25"

run_test "Terraform binary exists" \
    "docker exec $CONTAINER_NAME ls //workspace/terraform/terraform 2>/dev/null" \
    "terraform"

run_test "Terraform runs" \
    "docker exec $CONTAINER_NAME bash -c 'cd /workspace/terraform && ./terraform version' 2>/dev/null" \
    "Terraform v"

run_test "Make fmtcheck works" \
    "docker exec $CONTAINER_NAME bash -c 'cd /workspace/terraform && timeout 5 make fmtcheck' 2>&1" \
    "gofmtcheck"

# 3. GIT CONFIGURATION
print_section "3. Git Configuration Tests"

run_test "Git origin remote" \
    "docker exec $CONTAINER_NAME bash -c 'cd /workspace/terraform && git remote get-url origin' 2>/dev/null" \
    "terraform.git"

run_test "Git upstream remote" \
    "docker exec $CONTAINER_NAME bash -c 'cd /workspace/terraform && git remote get-url upstream' 2>/dev/null" \
    "hashicorp/terraform"

run_test "Terraform fork is clean" \
    "cd ../terraform 2>/dev/null && git status --short | wc -l" \
    "0"

run_test ".claude/ is git-ignored" \
    "cd ../terraform 2>/dev/null && git check-ignore .claude/" \
    ".claude/"

# 4. HELPER SCRIPTS
print_section "4. Helper Scripts Tests"

run_test "Helper directory exists" \
    "docker exec $CONTAINER_NAME ls -d //workspace/terraform-helpers 2>/dev/null" \
    "terraform-helpers"

run_test "prepare-pr.sh exists" \
    "docker exec $CONTAINER_NAME ls //workspace/terraform-helpers/prepare-pr.sh 2>/dev/null" \
    "prepare-pr.sh"

run_test "CONTRIBUTION_CHECKLIST exists" \
    "docker exec $CONTAINER_NAME ls //workspace/terraform-helpers/CONTRIBUTION_CHECKLIST.md 2>/dev/null" \
    "CONTRIBUTION"

run_test "No helpers in terraform fork" \
    "ls ../terraform 2>/dev/null | grep -c -E 'prepare-pr|CONTRIBUTION_CHECKLIST'" \
    "0"

# 5. MCP CONFIGURATION
print_section "5. MCP Server Configuration"

run_test "MCP config exists" \
    "ls -la .mcp.json 2>/dev/null" \
    ".mcp.json"

run_test "terraform-helper.js exists" \
    "ls .devcontainer/mcp-servers/terraform-helper.js 2>/dev/null" \
    "terraform-helper.js"

run_test "devcontainer-bridge exists" \
    "ls mcp-devcontainer-bridge/index.js 2>/dev/null" \
    "index.js"

run_test "MCP servers configured" \
    "grep 'terraform-helper' /c/repos/dev-env-terraform/.mcp.json 2>/dev/null | wc -l" \
    "2"

# 6. FILE SYSTEM INTEGRITY
print_section "6. File System Integrity Tests"

run_test "Workspace mount correct" \
    "docker exec $CONTAINER_NAME ls -d //workspace/terraform 2>/dev/null" \
    "workspace/terraform"

run_test "No dev files in terraform fork" \
    "ls ../terraform 2>/dev/null | grep -c -E '.devcontainer|mcp-servers|setup-mcp'" \
    "0"

run_test "terraform-helpers separate" \
    "ls -d terraform-helpers 2>/dev/null" \
    "terraform-helpers"

# 7. DOCUMENTATION
print_section "7. Documentation Tests"

run_test "README.md exists" \
    "ls README.md 2>/dev/null" \
    "README.md"

run_test "CLAUDE.md exists" \
    "ls CLAUDE.md 2>/dev/null" \
    "CLAUDE.md"

run_test "TERRAFORM_FORK_WORKFLOW.md exists" \
    "ls TERRAFORM_FORK_WORKFLOW.md 2>/dev/null" \
    "TERRAFORM_FORK_WORKFLOW.md"

run_test "Docs directory exists" \
    "ls -d docs 2>/dev/null" \
    "docs"

# 8. TESTING CAPABILITY
print_section "8. Testing Capability"

run_test "Go test runs" \
    "docker exec $CONTAINER_NAME bash -c 'cd //workspace/terraform && go test ./version 2>&1' 2>&1" \
    "ok"

run_test "Race detection works" \
    "docker exec $CONTAINER_NAME bash -c 'cd //workspace/terraform && go test -race ./version' 2>&1" \
    "ok" \
    "false"  # Optional - race detection can be slow

# SUMMARY
echo ""
echo -e "${BLUE}═══════════════════════════════════════════════════════════════${NC}"
echo -e "${BLUE}                        TEST SUMMARY${NC}"
echo -e "${BLUE}═══════════════════════════════════════════════════════════════${NC}"
echo ""
echo -e "Tests Passed:  ${GREEN}$TESTS_PASSED${NC}"
echo -e "Tests Failed:  ${RED}$TESTS_FAILED${NC}"
echo -e "Tests Skipped: ${YELLOW}$TESTS_SKIPPED${NC}"
echo ""

if [ $TESTS_FAILED -eq 0 ]; then
    echo -e "${GREEN}╔═══════════════════════════════════════════════════════════╗${NC}"
    echo -e "${GREEN}║     ✅ ALL REGRESSION TESTS PASSED SUCCESSFULLY! ✅      ║${NC}"
    echo -e "${GREEN}╚═══════════════════════════════════════════════════════════╝${NC}"
    echo ""
    echo "The Terraform DevContainer environment is fully operational!"
    echo "Fork remains pristine for PR submissions."
    exit 0
else
    echo -e "${RED}╔═══════════════════════════════════════════════════════════╗${NC}"
    echo -e "${RED}║         ❌ SOME TESTS FAILED - INVESTIGATION NEEDED       ║${NC}"
    echo -e "${RED}╚═══════════════════════════════════════════════════════════╝${NC}"
    echo ""
    echo -e "${RED}Failed tests:${NC}"
    for test in "${FAILED_TESTS[@]}"; do
        echo "  • $test"
    done
    echo ""
    echo "Troubleshooting steps:"
    echo "1. Check if Docker Desktop is running"
    echo "2. Ensure container is started: docker compose -f .devcontainer/docker-compose.yml up -d"
    echo "3. For MCP issues, restart Claude Code from dev-env-terraform directory"
    echo "4. Check logs: docker logs devcontainer-terraform-dev-1"
    exit 1
fi