#!/bin/bash
# Terraform Subagent Loader for Claude Code
# This script integrates specialized Terraform subagents with the development environment

set -e

AGENT_DIR="/workspace/.claude/agents"
CLAUDE_CONFIG_DIR="$HOME/.config/claude-code"

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

print_status() {
    echo -e "${GREEN}✓${NC} $1"
}

print_info() {
    echo -e "${YELLOW}ℹ${NC} $1"
}

# Create agent directory structure
setup_agent_directories() {
    print_info "Setting up subagent directories..."
    mkdir -p "$AGENT_DIR"
    mkdir -p "$CLAUDE_CONFIG_DIR"
    print_status "Agent directories created"
}

# Generate agent manifest
generate_agent_manifest() {
    print_info "Generating agent manifest..."
    cat > "$AGENT_DIR/manifest.json" << 'EOF'
{
  "version": "1.0",
  "agents": [
    {
      "name": "terraform-orchestrator",
      "description": "Coordinates Terraform development tasks",
      "primary": true,
      "triggers": ["terraform", "implement", "debug", "optimize"]
    },
    {
      "name": "terraform-core-analyzer",
      "description": "Analyzes graph engine and execution flow",
      "triggers": ["graph", "dag", "context", "execution"]
    },
    {
      "name": "terraform-provider-specialist",
      "description": "Provider and plugin system expert",
      "triggers": ["provider", "plugin", "schema", "grpc"]
    },
    {
      "name": "terraform-state-manager",
      "description": "State and backend operations specialist",
      "triggers": ["state", "backend", "workspace", "lock"]
    },
    {
      "name": "terraform-config-parser",
      "description": "HCL and configuration expert",
      "triggers": ["hcl", "config", "module", "parse"]
    },
    {
      "name": "terraform-test-engineer",
      "description": "Testing and quality assurance",
      "triggers": ["test", "coverage", "e2e", "fixture"]
    },
    {
      "name": "terraform-performance-optimizer",
      "description": "Performance analysis and optimization",
      "triggers": ["performance", "optimize", "profile", "benchmark"]
    }
  ],
  "workflows": {
    "feature-implementation": {
      "description": "Implement new Terraform feature",
      "agents": ["terraform-orchestrator", "terraform-core-analyzer", "terraform-test-engineer"],
      "parallel": false
    },
    "bug-investigation": {
      "description": "Debug and fix Terraform issues",
      "agents": ["terraform-test-engineer", "terraform-core-analyzer"],
      "parallel": true
    },
    "performance-optimization": {
      "description": "Optimize Terraform performance",
      "agents": ["terraform-performance-optimizer", "terraform-core-analyzer"],
      "parallel": true
    }
  }
}
EOF
    print_status "Agent manifest generated"
}

# Create agent launcher script
create_agent_launcher() {
    print_info "Creating agent launcher..."
    cat > "$AGENT_DIR/launch-agent.sh" << 'EOF'
#!/bin/bash
# Launch a specific Terraform subagent

AGENT_NAME=$1
TASK=$2

if [ -z "$AGENT_NAME" ]; then
    echo "Usage: launch-agent.sh <agent-name> [task]"
    echo "Available agents:"
    ls /workspace/.claude/agents/*.md | xargs -n1 basename | sed 's/.md//'
    exit 1
fi

AGENT_FILE="/workspace/.claude/agents/$AGENT_NAME.md"

if [ ! -f "$AGENT_FILE" ]; then
    echo "Agent $AGENT_NAME not found"
    exit 1
fi

echo "Launching $AGENT_NAME..."
echo "Task: ${TASK:-Interactive mode}"

# Export agent context
export TERRAFORM_AGENT="$AGENT_NAME"
export TERRAFORM_WORKSPACE="/workspace/terraform"

# Agent is now available for Claude Code to use
echo "Agent $AGENT_NAME is ready. Use 'Have $AGENT_NAME analyze...' in Claude Code"
EOF
    chmod +x "$AGENT_DIR/launch-agent.sh"
    print_status "Agent launcher created"
}

# Create workflow runner
create_workflow_runner() {
    print_info "Creating workflow runner..."
    cat > "$AGENT_DIR/run-workflow.sh" << 'EOF'
#!/bin/bash
# Run a multi-agent workflow for Terraform development

WORKFLOW=$1

case "$WORKFLOW" in
    "feature")
        echo "Starting feature implementation workflow..."
        echo "Agents: orchestrator → analyzer → test-engineer"
        ;;
    "debug")
        echo "Starting bug investigation workflow..."
        echo "Agents: test-engineer + analyzer (parallel)"
        ;;
    "optimize")
        echo "Starting performance optimization workflow..."
        echo "Agents: optimizer + analyzer (parallel)"
        ;;
    *)
        echo "Usage: run-workflow.sh [feature|debug|optimize]"
        exit 1
        ;;
esac

echo "Workflow $WORKFLOW initiated. Use agent commands in Claude Code."
EOF
    chmod +x "$AGENT_DIR/run-workflow.sh"
    print_status "Workflow runner created"
}

# Add aliases for easy agent access
setup_agent_aliases() {
    print_info "Setting up agent aliases..."
    cat >> ~/.bashrc << 'EOF'

# Terraform Subagent Aliases
alias agent-launch='/workspace/.claude/agents/launch-agent.sh'
alias agent-workflow='/workspace/.claude/agents/run-workflow.sh'
alias agent-list='ls /workspace/.claude/agents/*.md | xargs -n1 basename | sed "s/.md//"'
alias agent-help='echo "Available agents:"; agent-list; echo ""; echo "Launch: agent-launch <name>"; echo "Workflow: agent-workflow [feature|debug|optimize]"'

# Quick agent access
alias tf-core='agent-launch terraform-core-analyzer'
alias tf-provider='agent-launch terraform-provider-specialist'
alias tf-state='agent-launch terraform-state-manager'
alias tf-config='agent-launch terraform-config-parser'
alias tf-test='agent-launch terraform-test-engineer'
alias tf-perf='agent-launch terraform-performance-optimizer'
EOF
    print_status "Agent aliases configured"
}

# Main setup
main() {
    echo "🤖 Setting up Terraform Subagents..."
    
    setup_agent_directories
    generate_agent_manifest
    create_agent_launcher
    create_workflow_runner
    setup_agent_aliases
    
    print_status "Terraform subagents installed successfully!"
    echo ""
    echo "Quick Start:"
    echo "  • List agents: agent-list"
    echo "  • Launch agent: agent-launch <name>"
    echo "  • Run workflow: agent-workflow [feature|debug|optimize]"
    echo "  • Get help: agent-help"
    echo ""
    echo "In Claude Code, reference agents like:"
    echo "  'Have terraform-core-analyzer examine the graph builder'"
    echo "  'Use terraform-test-engineer to create tests for this feature'"
}

main "$@"