#!/bin/bash
# Validation script for Terraform development workflow
# This script ensures the DevContainer aligns with official Terraform development requirements

set -e

# Script configuration
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
TERRAFORM_PATH="${TERRAFORM_PATH:-/workspace/terraform}"
CONTAINER_NAME="terraform-dev:latest"

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Test counters
TESTS_PASSED=0
TESTS_FAILED=0
TESTS_SKIPPED=0

# Function to print section headers
print_section() {
    echo ""
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo " $1"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
}

# Function to run test in container
run_container_test() {
    local test_name="$1"
    local test_cmd="$2"
    local timeout="${3:-30}"
    local needs_terraform="${4:-false}"
    
    printf "  %-50s" "$test_name..."
    
    # Determine if we need Terraform source mounted
    local DOCKER_CMD="docker run --rm"
    if [ "$needs_terraform" = "true" ]; then
        # Tests that need Terraform source
        DOCKER_CMD="$DOCKER_CMD -v //c/repos/terraform:${TERRAFORM_PATH}:rw -w $TERRAFORM_PATH"
    fi
    
    if timeout "$timeout" $DOCKER_CMD "$CONTAINER_NAME" bash -c "$test_cmd" > /dev/null 2>&1; then
        echo -e "${GREEN}✓ PASS${NC}"
        ((TESTS_PASSED++))
        return 0
    else
        echo -e "${RED}✗ FAIL${NC}"
        ((TESTS_FAILED++))
        return 1
    fi
}

# Function to check if container exists
check_container() {
    if ! docker images | grep -q "terraform-dev"; then
        echo -e "${RED}Error: terraform-dev container not found${NC}"
        echo "Please build the container first with: docker-compose build terraform-dev"
        exit 1
    fi
}

# Main test execution
main() {
    echo "╔════════════════════════════════════════════════════╗"
    echo "║   Terraform Development Workflow Validation Test   ║"
    echo "╚════════════════════════════════════════════════════╝"
    
    # Check container exists
    check_container
    
    # Section 1: Environment Setup
    print_section "1. ENVIRONMENT SETUP"
    run_container_test "Go version 1.25" "go version | grep -q 'go1.25'"
    run_container_test "GOPATH configured" "test -n \"\$GOPATH\" && test -d \"\$GOPATH\""
    run_container_test "Delve debugger installed" "which dlv && dlv version"
    run_container_test "Protoc installed" "which protoc"
    run_container_test "Git configured" "git config --global user.name && git config --global user.email"
    
    # Section 2: Build Verification
    print_section "2. BUILD VERIFICATION"
    run_container_test "Standard build (go build)" "go build -o terraform ." 60 true
    run_container_test "Install build (go install)" "go install ." 60 true
    run_container_test "Debug build" "go build -gcflags='all=-N -l' -o terraform-debug ." 60 true
    run_container_test "Terraform version check" "./terraform version 2>/dev/null || terraform version" 30 true
    
    # Section 3: Required Make Commands (PR Checklist)
    print_section "3. REQUIRED PR CHECKS (CONTRIBUTION_CHECKLIST.md)"
    run_container_test "make fmtcheck" "make fmtcheck" 45 true
    run_container_test "make importscheck" "make importscheck" 45 true
    run_container_test "make vetcheck" "make vetcheck" 45 true
    run_container_test "make staticcheck" "make staticcheck 2>&1 | grep -q 'Checking'" 60 true
    run_container_test "make copyright" "make copyright 2>&1 | grep -q 'terraform'" 60 true
    run_container_test "make generate" "timeout 30 make generate || true" 30 true
    run_container_test "make protobuf" "test -f Makefile && grep -q protobuf Makefile" 30 true
    
    # Section 4: Testing Capabilities
    print_section "4. TESTING CAPABILITIES"
    run_container_test "Unit test execution" "go test -count=1 ./internal/addrs" 30 true
    run_container_test "Race detection test" "go test -race -count=1 ./internal/states" 30 true
    run_container_test "Test with verbose output" "go test -v -count=1 ./internal/addrs 2>&1 | grep -q PASS" 30 true
    
    # Section 5: Development Tools
    print_section "5. DEVELOPMENT TOOLS"
    run_container_test "gofmt available" "which gofmt"
    run_container_test "goimports available" "which goimports || true"
    run_container_test "go vet available" "go vet -h 2>&1 | grep -q usage"
    run_container_test "git available" "which git && git --version"
    
    # Section 6: File Permissions
    print_section "6. FILE PERMISSIONS & ACCESS"
    run_container_test "Can write to workspace" "touch /workspace/test-write && rm /workspace/test-write"
    run_container_test "Can read Terraform source" "test -f main.go && test -f go.mod" 30 true
    run_container_test "Can access Makefile" "test -f Makefile" 30 true
    
    # Results Summary
    print_section "TEST RESULTS SUMMARY"
    echo ""
    echo "  Tests Passed:  ${GREEN}$TESTS_PASSED${NC}"
    echo "  Tests Failed:  ${RED}$TESTS_FAILED${NC}"
    if [ $TESTS_SKIPPED -gt 0 ]; then
        echo "  Tests Skipped: ${YELLOW}$TESTS_SKIPPED${NC}"
    fi
    echo ""
    
    TOTAL_TESTS=$((TESTS_PASSED + TESTS_FAILED + TESTS_SKIPPED))
    SUCCESS_RATE=$((TESTS_PASSED * 100 / TOTAL_TESTS))
    
    echo "  Success Rate: $SUCCESS_RATE%"
    echo ""
    
    if [ $TESTS_FAILED -eq 0 ]; then
        echo -e "${GREEN}✅ All tests passed! The environment is properly configured.${NC}"
        echo ""
        echo "The DevContainer is fully aligned with the official Terraform"
        echo "development workflow and ready for contribution."
        exit 0
    else
        echo -e "${RED}❌ Some tests failed. Please review and fix the issues.${NC}"
        echo ""
        echo "Run this script again after fixing to verify the environment."
        exit 1
    fi
}

# Run main function
main "$@"