#!/bin/bash
# Host initialization script - runs on the host before container starts
# Ensures MCP servers have their dependencies installed

set -e  # Exit on any error
set -u  # Exit on undefined variable
set -o pipefail  # Exit on pipe failure

# Check if we're in the right directory
if [ ! -f ".mcp.json" ]; then
    echo "WARNING: .mcp.json not found - MCP servers will not be configured"
    echo "To enable MCP servers, open VS Code from the dev-env-terraform directory"
    # Don't exit with error - allow container to start without MCP
    exit 0
fi

# Check if Node.js is available
if ! command -v node &> /dev/null; then
    echo "Node.js not found on host - MCP servers will not be available"
    echo "Install Node.js to enable Claude Code MCP integration"
    exit 0
fi

# Check and install devcontainer-bridge dependencies if needed
if [ -d "mcp-devcontainer-bridge" ] && [ ! -d "mcp-devcontainer-bridge/node_modules" ]; then
    echo "Installing devcontainer-bridge dependencies..."
    (cd mcp-devcontainer-bridge && npm install --silent) || {
        echo "ERROR: Failed to install devcontainer-bridge dependencies"
        exit 1
    }
fi

# Check and install terraform-helper dependencies if needed
if [ -d ".devcontainer/mcp-servers" ] && [ ! -d ".devcontainer/mcp-servers/node_modules" ]; then
    echo "Installing terraform-helper dependencies..."
    (cd .devcontainer/mcp-servers && npm install --silent) || {
        echo "ERROR: Failed to install terraform-helper dependencies"
        exit 1
    }
fi

echo "MCP servers ready"