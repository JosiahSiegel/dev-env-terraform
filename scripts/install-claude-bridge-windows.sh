#!/bin/bash
# Bash wrapper for PowerShell installer - allows running from Git Bash on Windows
# This script detects the environment and runs the appropriate installer

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

echo -e "${YELLOW}Installing Claude MCP Bridge...${NC}"

# Detect if we're on Windows (Git Bash, MSYS, Cygwin)
if [[ "$OSTYPE" == "msys" ]] || [[ "$OSTYPE" == "cygwin" ]] || [[ "$OSTYPE" == "win32" ]] || [[ -n "$WINDIR" ]]; then
    echo "Detected Windows environment"
    
    # Check if PowerShell is available
    if command -v powershell &> /dev/null; then
        echo "Running PowerShell installer..."
        # Convert path for PowerShell
        SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
        powershell -ExecutionPolicy Bypass -File "$SCRIPT_DIR/install-claude-bridge.ps1"
        exit $?
    else
        echo -e "${RED}PowerShell not found. Please install PowerShell or run the installer directly.${NC}"
        exit 1
    fi
else
    # On Linux/Mac, run the shell script
    echo "Detected Unix-like environment"
    SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
    
    if [ -f "$SCRIPT_DIR/install-claude-bridge.sh" ]; then
        echo "Running shell installer..."
        bash "$SCRIPT_DIR/install-claude-bridge.sh"
        exit $?
    else
        echo -e "${RED}Shell installer not found at: $SCRIPT_DIR/install-claude-bridge.sh${NC}"
        exit 1
    fi
fi