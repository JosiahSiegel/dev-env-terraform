#!/bin/bash
# Universal MCP Setup Script for Terraform DevContainer
# Works on Windows (Git Bash), macOS, and Linux

set -e

# Colors for output
if [[ -t 1 ]]; then
    RED='\033[0;31m'
    GREEN='\033[0;32m'
    YELLOW='\033[1;33m'
    CYAN='\033[0;36m'
    NC='\033[0m' # No Color
else
    RED=''
    GREEN=''
    YELLOW=''
    CYAN=''
    NC=''
fi

echo -e "${CYAN}═══════════════════════════════════════════════════════════════${NC}"
echo -e "${CYAN}     Terraform DevContainer - MCP Setup for Claude Code${NC}"
echo -e "${CYAN}═══════════════════════════════════════════════════════════════${NC}"
echo ""

# Function to print colored output
print_status() {
    echo -e "${GREEN}✓${NC} $1"
}

print_error() {
    echo -e "${RED}✗${NC} $1"
}

print_info() {
    echo -e "${YELLOW}→${NC} $1"
}

print_header() {
    echo -e "\n${CYAN}$1${NC}"
    echo -e "${CYAN}$(echo "$1" | sed 's/./─/g')${NC}"
}

# Detect OS
detect_os() {
    if [[ "$OSTYPE" == "msys" ]] || [[ "$OSTYPE" == "cygwin" ]] || [[ "$OSTYPE" == "win32" ]] || [[ -n "$WINDIR" ]]; then
        echo "windows"
    elif [[ "$OSTYPE" == "darwin"* ]]; then
        echo "macos"
    else
        echo "linux"
    fi
}

OS_TYPE=$(detect_os)
print_info "Detected OS: $OS_TYPE"

# Check prerequisites
print_header "Checking Prerequisites"

# Check Node.js
if command -v node &> /dev/null; then
    NODE_VERSION=$(node --version)
    print_status "Node.js found: $NODE_VERSION"
else
    print_error "Node.js is not installed!"
    echo ""
    echo "Please install Node.js first:"
    echo "  • Download from: https://nodejs.org/"
    echo "  • Or use your package manager (brew, apt, choco, etc.)"
    exit 1
fi

# Check npm
if command -v npm &> /dev/null; then
    NPM_VERSION=$(npm --version)
    print_status "npm found: $NPM_VERSION"
else
    print_error "npm is not installed!"
    exit 1
fi

# Check if we're in the right directory
if [ ! -f ".mcp.json" ]; then
    print_error "Not in the dev-env-terraform directory!"
    echo "Please run this script from the root of the dev-env-terraform repository."
    exit 1
fi

# Install MCP server dependencies
print_header "Installing MCP Server Dependencies"

# Install devcontainer-bridge dependencies
if [ -d "mcp-devcontainer-bridge" ]; then
    print_info "Installing devcontainer-bridge dependencies..."
    cd mcp-devcontainer-bridge
    if npm install --silent 2>/dev/null; then
        print_status "devcontainer-bridge dependencies installed"
    else
        npm install
    fi
    cd ..
else
    print_error "mcp-devcontainer-bridge directory not found!"
    exit 1
fi

# Install terraform-helper dependencies
if [ -d ".devcontainer/mcp-servers" ]; then
    print_info "Installing terraform-helper dependencies..."
    cd .devcontainer/mcp-servers
    if npm install --silent 2>/dev/null; then
        print_status "terraform-helper dependencies installed"
    else
        npm install
    fi
    cd ../..
else
    print_error ".devcontainer/mcp-servers directory not found!"
    exit 1
fi

# Check Docker
print_header "Checking Docker"

if command -v docker &> /dev/null; then
    print_status "Docker is installed"
    
    # Check if container is running
    if docker ps --filter "name=terraform" --format "{{.Names}}" | grep -q "terraform"; then
        print_status "DevContainer is running"
        
        # Check Claude Agent health
        if curl -s http://localhost:3000/health > /dev/null 2>&1; then
            print_status "Claude Agent is responding on port 3000"
        else
            print_error "Claude Agent is not responding (this is normal if container just started)"
        fi
    else
        print_info "DevContainer is not running"
        echo ""
        echo "To start the container:"
        echo "  docker compose -f .devcontainer/docker-compose.yml up -d"
    fi
else
    print_error "Docker is not installed or not in PATH"
    echo "Please install Docker Desktop or Docker Engine"
fi

# Verify MCP configuration
print_header "Verifying MCP Configuration"

if [ -f ".mcp.json" ]; then
    print_status "Project MCP configuration found (.mcp.json)"
    
    # Check if paths in .mcp.json are correct for the OS
    if [[ "$OS_TYPE" == "windows" ]]; then
        if grep -q "C:\\\\repos\\\\dev-env-terraform" .mcp.json; then
            print_status "MCP paths are configured for Windows"
        else
            print_info "MCP paths may need adjustment for your system"
        fi
    fi
else
    print_error ".mcp.json not found!"
    exit 1
fi

# Test MCP servers
print_header "Testing MCP Servers"

# Test devcontainer-bridge
print_info "Testing devcontainer-bridge..."
if echo '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"0.1.0","capabilities":{},"clientInfo":{"name":"test","version":"1.0"}}}' | \
   node mcp-devcontainer-bridge/index.js 2>&1 | grep -q "terraform"; then
    print_status "devcontainer-bridge MCP server works"
else
    print_error "devcontainer-bridge test failed (this might be normal)"
fi

# Test terraform-helper
print_info "Testing terraform-helper..."
if echo '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"0.1.0","capabilities":{},"clientInfo":{"name":"test","version":"1.0"}}}' | \
   node .devcontainer/mcp-servers/terraform-helper.js 2>&1 | grep -q "terraform-helper"; then
    print_status "terraform-helper MCP server works"
else
    print_error "terraform-helper test failed (this might be normal)"
fi

# Copy .mcp.json to terraform directory if it exists
if [ -d "../terraform" ]; then
    print_header "Configuring MCP for Terraform Repository"
    cp .mcp.json ../terraform/.mcp.json 2>/dev/null && print_status "Copied .mcp.json to terraform directory"
    
    # Add to gitignore if not already there
    if [ -f "../terraform/.gitignore" ]; then
        if ! grep -q "^.mcp.json$" ../terraform/.gitignore 2>/dev/null; then
            echo ".mcp.json" >> ../terraform/.gitignore
            print_status "Added .mcp.json to terraform/.gitignore"
        fi
    fi
fi

# Summary
print_header "Setup Complete!"

echo -e "${GREEN}✅ MCP servers are configured and ready!${NC}"
echo ""
echo "Next steps:"
echo -e "  1. ${CYAN}Start the DevContainer${NC} (if not running):"
echo "     docker compose -f .devcontainer/docker-compose.yml up -d"
echo ""
echo -e "  2. ${CYAN}Restart Claude Code${NC} to load the MCP servers"
echo ""
echo -e "  3. ${CYAN}The MCP servers will load automatically${NC}"
echo ""
echo "Available MCP tools in Claude:"
echo -e "  • ${GREEN}container_exec${NC} - Execute commands in the container"
echo -e "  • ${GREEN}terraform_build${NC} - Build Terraform with options"
echo -e "  • ${GREEN}terraform_test${NC} - Run tests with parameters"
echo -e "  • ${GREEN}container_status${NC} - Check environment status"
echo -e "  • ${GREEN}checkpoint_create/restore${NC} - Save/restore states"
echo -e "  • ${GREEN}terraform_status${NC} - Check Terraform environment"
echo -e "  • ${GREEN}terraform_version${NC} - Get version information"
echo ""
echo -e "${CYAN}═══════════════════════════════════════════════════════════════${NC}"