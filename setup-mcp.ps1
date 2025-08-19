# PowerShell script to setup MCP servers for new developers
# This script installs dependencies for the project's MCP servers

$ErrorActionPreference = "Stop"

Write-Host "Setting up MCP servers for Terraform DevContainer..." -ForegroundColor Cyan

# Check if Node.js is installed
try {
    $nodeVersion = node --version
    Write-Host "Node.js version: $nodeVersion" -ForegroundColor Green
} catch {
    Write-Host "Node.js is required but not installed." -ForegroundColor Yellow
    Write-Host "Please install Node.js from https://nodejs.org/" -ForegroundColor Yellow
    exit 1
}

# Install dependencies for devcontainer-bridge
Write-Host "Installing devcontainer-bridge dependencies..." -ForegroundColor Yellow
Push-Location mcp-devcontainer-bridge
try {
    npm install --silent
    Write-Host "✓ devcontainer-bridge ready" -ForegroundColor Green
} finally {
    Pop-Location
}

# Install dependencies for terraform-helper
Write-Host "Installing terraform-helper dependencies..." -ForegroundColor Yellow
Push-Location .devcontainer\mcp-servers
try {
    npm install --silent
    Write-Host "✓ terraform-helper ready" -ForegroundColor Green
} finally {
    Pop-Location
}

Write-Host ""
Write-Host "MCP servers setup complete!" -ForegroundColor Green
Write-Host ""
Write-Host "The following MCP servers are now available in this project:"
Write-Host "  • devcontainer-bridge - Container control and Terraform tools"
Write-Host "  • terraform-helper - Terraform development utilities"
Write-Host ""
Write-Host "These will load automatically when you open this project in Claude Code."
Write-Host ""
Write-Host "Next steps:" -ForegroundColor Cyan
Write-Host "  1. Start the DevContainer: docker compose -f .devcontainer/docker-compose.yml up -d"
Write-Host "  2. Open this project in Claude Code"
Write-Host "  3. The MCP servers will be available automatically"