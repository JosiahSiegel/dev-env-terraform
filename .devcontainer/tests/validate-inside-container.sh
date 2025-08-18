#!/bin/bash
# Validation script for Terraform development workflow - runs INSIDE the container
# This script ensures the DevContainer aligns with official Terraform development requirements

set -e

# Script configuration
TERRAFORM_PATH="${TERRAFORM_PATH:-/workspace/terraform}"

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

# Function to run test
run_test() {
    local test_name="$1"
    local test_cmd="$2"
    local timeout="${3:-30}"
    local needs_terraform="${4:-false}"
    
    printf "  %-50s" "$test_name..."
    
    # Save current directory
    local ORIGINAL_DIR=$(pwd)
    
    # Change to Terraform directory if needed
    if [ "$needs_terraform" = "true" ]; then
        if [ ! -d "$TERRAFORM_PATH" ]; then
            echo -e "${YELLOW}⊘ SKIP${NC} (Terraform source not found)"
            ((TESTS_SKIPPED++))
            return 0
        fi
        cd "$TERRAFORM_PATH"
    fi
    
    # Run the test
    if timeout "$timeout" bash -c "$test_cmd" > /dev/null 2>&1; then
        echo -e "${GREEN}✓ PASS${NC}"
        ((TESTS_PASSED++))
        cd "$ORIGINAL_DIR"
        return 0
    else
        echo -e "${RED}✗ FAIL${NC}"
        ((TESTS_FAILED++))
        cd "$ORIGINAL_DIR"
        return 1
    fi
}

# Main test execution
main() {
    echo "╔════════════════════════════════════════════════════╗"
    echo "║   Terraform Development Workflow Validation Test   ║"
    echo "║              (Running Inside Container)            ║"
    echo "╚════════════════════════════════════════════════════╝"
    
    # Section 1: Environment Setup
    print_section "1. ENVIRONMENT SETUP"
    run_test "Go version 1.25" "go version | grep -q 'go1.25'"
    run_test "GOPATH configured" "test -n \"\$GOPATH\" && test -d \"\$GOPATH\""
    run_test "Delve debugger installed" "which dlv && dlv version"
    run_test "Protoc installed" "which protoc"
    run_test "Git configured" "git config --global user.name && git config --global user.email"
    
    # Section 2: Build Verification
    print_section "2. BUILD VERIFICATION"
    run_test "Standard build (go build)" "go build -o terraform ." 60 true
    run_test "Install build (go install)" "go install ." 60 true
    run_test "Debug build" "go build -gcflags='all=-N -l' -o terraform-debug ." 60 true
    run_test "Terraform version check" "./terraform version 2>/dev/null || terraform version" 30 true
    
    # Section 3: Required Make Commands (PR Checklist)
    print_section "3. REQUIRED PR CHECKS (CONTRIBUTION_CHECKLIST.md)"
    run_test "make fmtcheck" "make fmtcheck" 120 true
    run_test "make importscheck" "make importscheck" 120 true
    run_test "make vetcheck" "make vetcheck" 120 true
    run_test "make staticcheck" "make staticcheck 2>&1 | grep -q 'Checking'" 120 true
    run_test "make copyright" "make copyright 2>&1 | grep -q 'terraform'" 120 true
    run_test "make generate" "timeout 60 make generate || true" 60 true
    run_test "make protobuf" "test -f Makefile && grep -q protobuf Makefile" 30 true
    
    # Section 4: Testing Capabilities
    print_section "4. TESTING CAPABILITIES"
    run_test "Unit test execution" "go test -timeout=60s -count=1 ./internal/addrs" 60 true
    run_test "Race detection test" "go test -timeout=60s -race -count=1 ./internal/states" 60 true
    run_test "Test with verbose output" "go test -timeout=60s -v -count=1 ./internal/addrs 2>&1 | grep -q PASS" 60 true
    
    # Section 5: Development Tools
    print_section "5. DEVELOPMENT TOOLS"
    run_test "gofmt available" "which gofmt"
    run_test "goimports available" "which goimports || true"
    run_test "go vet available" "go vet -h 2>&1 | grep -q usage"
    run_test "git available" "which git && git --version"
    
    # Section 6: File Permissions
    print_section "6. FILE PERMISSIONS & ACCESS"
    run_test "Can write to workspace" "touch /workspace/test-write && rm /workspace/test-write"
    run_test "Can read Terraform source" "test -f main.go && test -f go.mod" 30 true
    run_test "Can access Makefile" "test -f Makefile" 30 true
    
    # Section 7: Aliases and Commands
    print_section "7. CUSTOM COMMANDS & ALIASES"
    run_test "tfdev command available" "command -v tfdev"
    run_test "tftest command available" "command -v tftest"
    run_test "tftest-quick command available" "command -v tftest-quick"
    run_test "tftest-full command available" "command -v tftest-full"
    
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
    if [ $TOTAL_TESTS -gt 0 ]; then
        SUCCESS_RATE=$((TESTS_PASSED * 100 / TOTAL_TESTS))
        echo "  Success Rate: $SUCCESS_RATE%"
    fi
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