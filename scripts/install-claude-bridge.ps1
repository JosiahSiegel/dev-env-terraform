# PowerShell script to install Claude DevContainer Bridge on Windows host
# Run with: powershell -ExecutionPolicy Bypass -File .\scripts\install-claude-bridge.ps1

$ErrorActionPreference = "Stop"

Write-Host "Installing Claude DevContainer Bridge..." -ForegroundColor Cyan

# Check if Node.js is installed
try {
    $nodeVersion = node --version
    Write-Host "Node.js found: $nodeVersion" -ForegroundColor Green
} catch {
    Write-Host "Node.js not found. Please install Node.js first." -ForegroundColor Red
    Write-Host "  Download from: https://nodejs.org/" -ForegroundColor Yellow
    exit 1
}

# Get MCP configuration directory
$mcpDir = "$env:APPDATA\claude-mcp"
if (-not (Test-Path $mcpDir)) {
    Write-Host "Creating MCP directory..." -ForegroundColor Yellow
    New-Item -ItemType Directory -Path $mcpDir -Force | Out-Null
}

# Copy bridge files
$bridgeDir = "$mcpDir\devcontainer-bridge"
Write-Host "Installing bridge to $bridgeDir..." -ForegroundColor Yellow

if (Test-Path $bridgeDir) {
    Write-Host "Removing existing installation..." -ForegroundColor Yellow
    Remove-Item -Path $bridgeDir -Recurse -Force
}

# Copy files
Copy-Item -Path ".\mcp-devcontainer-bridge" -Destination $bridgeDir -Recurse -Force

# Install dependencies
Write-Host "Installing dependencies..." -ForegroundColor Yellow
Push-Location $bridgeDir
try {
    npm install --production
    Write-Host "Dependencies installed" -ForegroundColor Green
} finally {
    Pop-Location
}

# Update MCP configuration
$configFile = "$mcpDir\claude_config.json"

# Create configuration object
if (Test-Path $configFile) {
    Write-Host "Updating existing MCP configuration..." -ForegroundColor Yellow
    $configContent = Get-Content $configFile -Raw
    $config = $configContent | ConvertFrom-Json
    
    # Ensure mcpServers exists
    if (-not $config.mcpServers) {
        $config | Add-Member -NotePropertyName "mcpServers" -NotePropertyValue ([PSCustomObject]@{})
    }
    
    # Add or update the devcontainer-bridge entry
    if ($config.mcpServers.PSObject.Properties["devcontainer-bridge"]) {
        $config.mcpServers."devcontainer-bridge" = [PSCustomObject]@{
            command = "node"
            args = @("$bridgeDir\index.js")
            env = [PSCustomObject]@{
                CONTAINER_API = "http://localhost:3000"
            }
        }
    } else {
        $config.mcpServers | Add-Member -NotePropertyName "devcontainer-bridge" -NotePropertyValue ([PSCustomObject]@{
            command = "node"
            args = @("$bridgeDir\index.js")
            env = [PSCustomObject]@{
                CONTAINER_API = "http://localhost:3000"
            }
        })
    }
} else {
    Write-Host "Creating new MCP configuration..." -ForegroundColor Yellow
    $config = [PSCustomObject]@{
        mcpServers = [PSCustomObject]@{
            "devcontainer-bridge" = [PSCustomObject]@{
                command = "node"
                args = @("$bridgeDir\index.js")
                env = [PSCustomObject]@{
                    CONTAINER_API = "http://localhost:3000"
                }
            }
        }
    }
}

# Save configuration
try {
    $jsonContent = $config | ConvertTo-Json -Depth 10
    # Ensure the file path is correct
    if (-not (Test-Path (Split-Path $configFile))) {
        New-Item -ItemType Directory -Path (Split-Path $configFile) -Force | Out-Null
    }
    $jsonContent | Out-File -FilePath $configFile -Encoding UTF8 -Force
    Write-Host "MCP configuration updated at: $configFile" -ForegroundColor Green
} catch {
    Write-Host "Failed to save configuration: $_" -ForegroundColor Red
    Write-Host "  Please ensure you have write permissions to: $configFile" -ForegroundColor Yellow
    exit 1
}

# Verify installation
Write-Host ""
Write-Host "Installation Summary:" -ForegroundColor Cyan
Write-Host "  Bridge installed to: $bridgeDir" -ForegroundColor White
Write-Host "  Configuration saved to: $configFile" -ForegroundColor White

Write-Host ""
Write-Host "Next Steps:" -ForegroundColor Cyan
Write-Host "  1. Start the DevContainer" -ForegroundColor White
Write-Host "  2. Restart Claude Code" -ForegroundColor White
Write-Host "  3. The 'devcontainer-bridge' MCP server will be available" -ForegroundColor White

Write-Host ""
Write-Host "Installation complete!" -ForegroundColor Green