#!/bin/bash
# Comprehensive test script for Terraform DevContainer

set -e

# Colors
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo "🧪 Testing Terraform DevContainer Environment"
echo "============================================"

# Function to check command
check_command() {
    local cmd="$1"
    local expected="$2"
    echo -n "Testing: $cmd ... "
    
    if docker exec devcontainer-terraform-dev-1 bash -c "$cmd" > /dev/null 2>&1; then
        echo -e "${GREEN}✓${NC}"
        return 0
    else
        echo -e "${RED}✗${NC}"
        return 1
    fi
}

# Function to test with output
test_with_output() {
    local description="$1"
    local cmd="$2"
    echo ""
    echo "📋 $description"
    echo "---"
    if docker exec devcontainer-terraform-dev-1 bash -c "$cmd"; then
        echo -e "${GREEN}✓ Success${NC}"
    else
        echo -e "${RED}✗ Failed${NC}"
        FAILED_TESTS=$((FAILED_TESTS + 1))
    fi
    echo ""
}

FAILED_TESTS=0

# 1. Container Health
echo ""
echo "1️⃣ Container Health"
echo "-------------------"
check_command "echo 'Container is running'" ""

# 2. Go Environment
echo ""
echo "2️⃣ Go Environment"
echo "-----------------"
check_command "go version | grep -q 'go1.25'" "Go 1.25"
check_command "which go" "Go binary"
check_command "echo \$GOPATH | grep -q '/go'" "GOPATH set"

# 3. Terraform Build
echo ""
echo "3️⃣ Terraform Build"
echo "------------------"
test_with_output "Building Terraform" "cd /workspace/terraform && go build -o /tmp/terraform . && /tmp/terraform version"

# 4. Make Commands
echo ""
echo "4️⃣ Make Commands"
echo "----------------"
check_command "cd /workspace/terraform && timeout 30 make fmtcheck" "make fmtcheck"
check_command "cd /workspace/terraform && timeout 30 make vetcheck" "make vetcheck"

# 5. Development Tools
echo ""
echo "5️⃣ Development Tools"
echo "--------------------"
check_command "which dlv" "Delve debugger"
check_command "which protoc" "Protocol Buffers"
check_command "which git" "Git"
check_command "git config --global --get-all safe.directory | grep -q '*'" "Git safe dirs"

# 6. Claude Agent
echo ""
echo "6️⃣ Claude Agent"
echo "---------------"
if curl -s http://localhost:3000/health > /dev/null 2>&1; then
    echo -e "Claude Agent: ${GREEN}✓ Running${NC}"
    curl -s http://localhost:3000/status | python -m json.tool | head -10
else
    echo -e "Claude Agent: ${YELLOW}⚠ Not running${NC}"
    echo "Starting agent..."
    docker exec -d devcontainer-terraform-dev-1 bash -c "cd /opt/claude-agent && node server.js > /workspace/logs/claude-agent.log 2>&1"
    sleep 3
    if curl -s http://localhost:3000/health > /dev/null 2>&1; then
        echo -e "Claude Agent: ${GREEN}✓ Started successfully${NC}"
    else
        echo -e "Claude Agent: ${RED}✗ Failed to start${NC}"
        FAILED_TESTS=$((FAILED_TESTS + 1))
    fi
fi

# 7. Test Commands/Aliases
echo ""
echo "7️⃣ Test Commands"
echo "----------------"
test_with_output "Testing tfhelp command" "source /workspace/.devcontainer/scripts/terraform-aliases.sh && tfhelp | head -5"

# 8. File System
echo ""
echo "8️⃣ File System"
echo "--------------"
check_command "ls -la /workspace/terraform/go.mod" "Terraform source"
check_command "ls -la /workspace/.devcontainer" "DevContainer files"
check_command "ls -la /workspace/logs" "Logs directory"

# 9. Test Quick Build
echo ""
echo "9️⃣ Quick Integration Test"
echo "-------------------------"
test_with_output "Running quick test" "cd /workspace/terraform && go test -timeout=30s -count=1 ./internal/addrs 2>&1 | head -20"

# Summary
echo ""
echo "========================================="
if [ $FAILED_TESTS -eq 0 ]; then
    echo -e "${GREEN}✅ All tests passed!${NC}"
    echo "The DevContainer is fully functional."
else
    echo -e "${RED}❌ $FAILED_TESTS test(s) failed${NC}"
    echo "Please check the errors above."
fi
echo "========================================="

exit $FAILED_TESTS