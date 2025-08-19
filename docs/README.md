# Documentation Index

Welcome to the Terraform DevContainer documentation! This directory contains all technical documentation for the development environment.

## 📚 Core Documentation

### For Claude/AI Development
- **[CLAUDE.md](../CLAUDE.md)** - Primary reference for Claude Code with MCP integration instructions
  - ⚠️ **IMPORTANT**: This file MUST remain in the root directory for Claude to automatically find it
- **[MCP_CAPABILITIES.md](MCP_CAPABILITIES.md)** - Complete MCP server capabilities and tool reference
- **[CLAUDE_OPTIMAL_INTEGRATION.md](CLAUDE_OPTIMAL_INTEGRATION.md)** - Best practices for Claude integration
- **[AI_CONTEXT.md](AI_CONTEXT.md)** - AI-specific context and guidelines

### Development Workflow
- **[DEVELOPMENT-WORKFLOW.md](DEVELOPMENT-WORKFLOW.md)** - Official Terraform development workflow
- **[REGRESSION_TEST_GUIDE.md](REGRESSION_TEST_GUIDE.md)** - Full regression testing guide for AI agents
- **[WORKFLOW-TEST-RESULTS.md](WORKFLOW-TEST-RESULTS.md)** - Test results and validation
- **[CHANGES.md](CHANGES.md)** - Recent changes and updates

### Setup & Configuration
- **[CLAUDE_BRIDGE_README.md](CLAUDE_BRIDGE_README.md)** - MCP bridge setup and configuration
- **[CLAUDE_CODE_SETUP.md](CLAUDE_CODE_SETUP.md)** - Claude Code environment setup
- **[../README.md](../README.md)** - Main project README with quick start

## 🎯 Quick Reference

### For New Developers
1. Start with [README.md](../README.md) for setup
2. Review [DEVELOPMENT-WORKFLOW.md](DEVELOPMENT-WORKFLOW.md) for workflow
3. Check [MCP_CAPABILITIES.md](MCP_CAPABILITIES.md) for available tools

### For Claude Code Users
1. **MUST READ**: [CLAUDE.md](../CLAUDE.md) - Contains MCP tool usage
2. Reference [MCP_CAPABILITIES.md](MCP_CAPABILITIES.md) for tool details
3. Follow [CLAUDE_OPTIMAL_INTEGRATION.md](CLAUDE_OPTIMAL_INTEGRATION.md) for best practices

### For Contributors
1. Follow [DEVELOPMENT-WORKFLOW.md](DEVELOPMENT-WORKFLOW.md)
2. Check [CHANGES.md](CHANGES.md) for recent updates
3. Validate with [WORKFLOW-TEST-RESULTS.md](WORKFLOW-TEST-RESULTS.md)

## 🛠️ MCP Server Documentation

The DevContainer includes two MCP servers that provide direct control:

### devcontainer-bridge
- **Location**: `mcp-devcontainer-bridge/`
- **Purpose**: Container control and Terraform operations
- **Key Tools**: `container_exec`, `terraform_build`, `terraform_test`
- **Documentation**: [MCP_CAPABILITIES.md](MCP_CAPABILITIES.md)

### terraform-helper
- **Location**: `.devcontainer/mcp-servers/`
- **Purpose**: Host-side Terraform utilities
- **Key Tools**: `terraform_status`, `terraform_version`, `docker_status`
- **Documentation**: [MCP_CAPABILITIES.md](MCP_CAPABILITIES.md)

## 📋 Documentation Standards

When updating documentation:

1. **CLAUDE.md** - Keep MCP tool references current
2. **MCP_CAPABILITIES.md** - Document all tool changes
3. **DEVELOPMENT-WORKFLOW.md** - Align with official Terraform workflow
4. **README.md** - Keep quick start instructions simple

## 🔍 Finding Information

| Topic | Document |
|-------|----------|
| MCP Tools | [MCP_CAPABILITIES.md](MCP_CAPABILITIES.md) |
| Claude Usage | [CLAUDE.md](../CLAUDE.md) |
| Development Flow | [DEVELOPMENT-WORKFLOW.md](DEVELOPMENT-WORKFLOW.md) |
| Regression Testing | [REGRESSION_TEST_GUIDE.md](REGRESSION_TEST_GUIDE.md) |
| Setup Instructions | [README.md](../README.md) |
| Bridge Configuration | [CLAUDE_BRIDGE_README.md](CLAUDE_BRIDGE_README.md) |
| Test Results | [WORKFLOW-TEST-RESULTS.md](WORKFLOW-TEST-RESULTS.md) |
| Recent Changes | [CHANGES.md](CHANGES.md) |

## 💡 Tips

- **For Claude**: Always check CLAUDE.md first - it has MCP tool instructions
- **For Developers**: The MCP servers provide direct container control
- **For Testing**: Use MCP tools instead of manual commands
- **For Debugging**: Check MCP_CAPABILITIES.md for troubleshooting

## 📝 Maintenance

To keep documentation current:
1. Update CLAUDE.md when MCP tools change
2. Update MCP_CAPABILITIES.md with new capabilities
3. Keep this index updated with new documents
4. Ensure all paths are correct after moving files