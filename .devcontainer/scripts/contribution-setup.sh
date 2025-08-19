#!/bin/bash
# HashiCorp Terraform Contribution Workflow Setup
# Configures the DevContainer environment to meet all HashiCorp contribution requirements
# Sets up Git configuration, aliases, and helper scripts for PR submission
# Aligns with official Terraform CONTRIBUTING.md and CONTRIBUTION_CHECKLIST.md

set -e

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

print_status() {
    echo -e "${GREEN}✓${NC} $1"
}

print_info() {
    echo -e "${YELLOW}ℹ${NC} $1"
}

print_error() {
    echo -e "${RED}✗${NC} $1"
}

# Configure Git for HashiCorp contribution requirements
setup_git_config() {
    print_info "Configuring Git for HashiCorp contributions..."
    
    # Set up commit signing (DCO not required, but CLA is)
    git config --global commit.gpgsign false
    
    # Configure proper line endings
    git config --global core.autocrlf input
    
    # Set up commit template
    cat > ~/.gitmessage << 'EOF'
# <type>: <subject> (50 chars max)

# <body> (Wrap at 72 chars)

# Why is this change necessary?
# How does it address the issue?
# What side effects does it have?

# Include a link to the GitHub issue if applicable
# Fixes #<issue-number>

# Types: build, ci, docs, feat, fix, perf, refactor, style, test
EOF
    
    git config --global commit.template ~/.gitmessage
    print_status "Git configured for contributions"
}

# Install changelog tool (changie)
install_changie() {
    print_info "Installing changie for changelog management..."
    
    if ! command -v npx &> /dev/null; then
        print_info "Installing Node.js for npx..."
        curl -fsSL https://deb.nodesource.com/setup_lts.x | sudo -E bash -
        sudo apt-get install -y nodejs
    fi
    
    # Changie will be installed on demand via npx
    print_status "Changie ready (will use npx)"
}

# Set up pre-commit hooks for code quality
setup_precommit_hooks() {
    print_info "Setting up pre-commit hooks..."
    
    # Create pre-commit hook in dev environment, not in terraform fork
    mkdir -p /workspace/terraform-helpers
    cat > /workspace/terraform-helpers/pre-commit << 'EOF'
#!/bin/bash
# Pre-commit hook for Terraform contribution requirements

echo "Running pre-commit checks..."

# Run format check
echo "Checking code formatting..."
if ! make -C /workspace/terraform fmtcheck 2>/dev/null; then
    echo "❌ Format check failed. Run 'make fmt' to fix."
    exit 1
fi

# Run imports check
echo "Checking import statements..."
if ! make -C /workspace/terraform importscheck 2>/dev/null; then
    echo "❌ Import check failed. Run 'make fmt' to fix."
    exit 1
fi

# Run vet check
echo "Running go vet..."
if ! make -C /workspace/terraform vetcheck 2>/dev/null; then
    echo "❌ Vet check failed. Fix the issues reported by go vet."
    exit 1
fi

# Check for generated files
echo "Checking generated files..."
cd /workspace/terraform
if [[ -n "$(git diff --name-only --cached | grep -E '\.(pb\.go|go)$')" ]]; then
    echo "⚠️  Modified Go files detected. Make sure to run 'make generate' if needed."
fi

echo "✅ Pre-commit checks passed!"
EOF
    
    chmod +x /workspace/terraform-helpers/pre-commit
    print_status "Pre-commit hook created in /workspace/terraform-helpers/"
    print_info "To use: cp /workspace/terraform-helpers/pre-commit /workspace/terraform/.git/hooks/"
}

# Create PR preparation script
create_pr_workflow() {
    print_info "Creating PR preparation workflow..."
    
    cat > /workspace/terraform-helpers/prepare-pr.sh << 'EOF'
#!/bin/bash
# Prepare a pull request for HashiCorp Terraform

set -e

echo "🚀 Preparing PR for HashiCorp Terraform"
echo "======================================="

# Check current branch
CURRENT_BRANCH=$(git branch --show-current)
if [ "$CURRENT_BRANCH" = "main" ]; then
    echo "❌ Cannot prepare PR from main branch"
    echo "Create a feature branch first: git checkout -b feature/your-feature"
    exit 1
fi

echo "Current branch: $CURRENT_BRANCH"

# 1. Sync with upstream
echo ""
echo "1️⃣ Syncing with upstream..."
git fetch upstream
git rebase upstream/main

# 2. Run all required checks
echo ""
echo "2️⃣ Running code quality checks..."

echo "  • Format check..."
make fmtcheck || (echo "Run 'make fmt' to fix" && exit 1)

echo "  • Imports check..."
make importscheck || (echo "Run 'make fmt' to fix" && exit 1)

echo "  • Vet check..."
make vetcheck || exit 1

echo "  • Static check..."
make staticcheck || exit 1

echo "  • Copyright check..."
make copyright || (echo "Run 'make copyrightfix' to fix" && exit 1)

# 3. Generate code if needed
echo ""
echo "3️⃣ Checking generated code..."
make generate
make protobuf

if [[ -n "$(git status --porcelain)" ]]; then
    echo "⚠️  Generated files changed. Committing them..."
    git add .
    git commit -m "Update generated files"
fi

# 4. Run tests
echo ""
echo "4️⃣ Running tests..."

echo "  • Unit tests..."
go test ./... || exit 1

echo "  • Race tests (critical packages)..."
go test -race ./internal/terraform ./internal/command ./internal/states || exit 1

# 5. Check if changelog needed
echo ""
echo "5️⃣ Checking changelog requirements..."
if git diff upstream/main --name-only | grep -qE '(internal/|command/)'; then
    echo "⚠️  User-facing changes detected. You may need a changelog entry."
    echo "Run: npx changie new"
fi

# 6. Final status
echo ""
echo "✅ PR preparation complete!"
echo ""
echo "Next steps:"
echo "1. Push your branch: git push origin $CURRENT_BRANCH"
echo "2. Open PR at: https://github.com/hashicorp/terraform/compare/main...JosiahSiegel:terraform:$CURRENT_BRANCH"
echo "3. Fill out the PR template completely"
echo "4. Reference any related issues"
echo "5. Wait for CLA bot and sign if needed"
EOF
    
    chmod +x /workspace/terraform-helpers/prepare-pr.sh
    print_status "PR preparation script created in /workspace/terraform-helpers/"
}

# Create contribution checklist
create_contribution_checklist() {
    print_info "Creating contribution checklist..."
    
    cat > /workspace/terraform-helpers/CONTRIBUTION_CHECKLIST.md << 'EOF'
# Terraform Contribution Checklist

## Before Starting Work
- [ ] Check if an issue exists for your change
- [ ] If no issue exists, create one and discuss the change
- [ ] Get feedback on the approach before implementing

## Development
- [ ] Create a feature branch from main
- [ ] Write tests for your changes
- [ ] Follow existing code patterns and style
- [ ] Keep changes focused and minimal

## Before Submitting PR

### Code Quality (REQUIRED)
- [ ] Run `make fmtcheck` - Code formatting
- [ ] Run `make importscheck` - Import organization  
- [ ] Run `make vetcheck` - Go vet analysis
- [ ] Run `make staticcheck` - Static analysis
- [ ] Run `make copyright` - Copyright headers
- [ ] Run `make generate` - Generated code
- [ ] Run `make protobuf` - Protocol buffers

### Testing (REQUIRED)
- [ ] Run `go test ./...` - All unit tests pass
- [ ] Run `go test -race ./internal/terraform ./internal/command ./internal/states` - Race condition tests
- [ ] Add tests for new functionality
- [ ] Update tests for changed functionality

### Documentation
- [ ] Add changelog entry if user-facing: `npx changie new`
- [ ] Update relevant documentation
- [ ] Add code comments for complex logic

### PR Submission
- [ ] Sync with upstream: `git fetch upstream && git rebase upstream/main`
- [ ] Push to fork: `git push origin feature-branch`
- [ ] Create PR against `hashicorp/terraform:main`
- [ ] Fill out PR template completely
- [ ] Reference related issues
- [ ] Sign CLA when prompted

## PR Review Process
- [ ] Address all reviewer feedback
- [ ] Keep PR updated with main branch
- [ ] Be patient - reviews may take time
- [ ] Don't force push after review starts

## Tips for Success
- Small, focused PRs are reviewed faster
- Include tests to demonstrate the change works
- Explain the "why" not just the "what"
- Be responsive to feedback
- Follow up on stalled PRs politely
EOF
    
    print_status "Contribution checklist created"
}

# Add contribution helpers to bashrc
add_contribution_aliases() {
    print_info "Adding contribution helper aliases..."
    
    cat >> ~/.bashrc << 'EOF'

# Terraform Contribution Helpers
alias pr-prepare='/workspace/terraform/prepare-pr.sh'
alias pr-checks='make -C /workspace/terraform fmtcheck importscheck vetcheck staticcheck copyright'
alias pr-test='go test -C /workspace/terraform ./... && go test -race -C /workspace/terraform ./internal/terraform ./internal/command ./internal/states'
alias pr-sync='cd /workspace/terraform && git fetch upstream && git rebase upstream/main'
alias pr-changelog='cd /workspace/terraform && npx changie new'
alias pr-status='cd /workspace/terraform && echo "Branch: $(git branch --show-current)" && git status --short'

# Quick quality checks
alias tf-fmt='make -C /workspace/terraform fmt'
alias tf-fmtcheck='make -C /workspace/terraform fmtcheck'
alias tf-vet='make -C /workspace/terraform vetcheck'
alias tf-static='make -C /workspace/terraform staticcheck'
alias tf-generate='make -C /workspace/terraform generate protobuf'
alias tf-allchecks='make -C /workspace/terraform fmtcheck importscheck vetcheck staticcheck copyright'

# Show contribution help
contribution-help() {
    echo "Terraform Contribution Commands:"
    echo "  pr-prepare    - Run full PR preparation workflow"
    echo "  pr-checks     - Run all code quality checks"
    echo "  pr-test       - Run required tests"
    echo "  pr-sync       - Sync with upstream/main"
    echo "  pr-changelog  - Create changelog entry"
    echo "  pr-status     - Show current branch and changes"
    echo ""
    echo "Quick Fixes:"
    echo "  tf-fmt        - Auto-format code"
    echo "  tf-generate   - Generate code and protobuf"
    echo "  tf-allchecks  - Run all quality checks"
    echo ""
    echo "Workflow:"
    echo "  1. Create feature branch"
    echo "  2. Make changes and test"
    echo "  3. Run 'pr-prepare'"
    echo "  4. Push and create PR"
}
EOF
    
    print_status "Contribution aliases added"
}

# Create GitHub PR template helper
create_pr_template_helper() {
    print_info "Creating PR template helper..."
    
    cat > /workspace/terraform-helpers/pull_request_template_helper.md << 'EOF'
# PR Template Guide for Terraform

## Title Format
`<type>: <description>`

Types:
- `build`: Build system changes
- `ci`: CI/CD changes
- `docs`: Documentation only
- `feat`: New feature
- `fix`: Bug fix
- `perf`: Performance improvement
- `refactor`: Code refactoring
- `test`: Test changes

## PR Description Structure

### Problem Statement
Clearly describe the problem this PR solves. Reference the issue number.

### Solution Approach
Explain your implementation approach and why you chose it.

### Testing
Describe how you tested the changes:
- Unit tests added/modified
- Manual testing performed
- Edge cases considered

### Checklist
- [ ] Tests added/updated
- [ ] Changelog entry added (if user-facing)
- [ ] Documentation updated
- [ ] Code follows project style
- [ ] PR is focused on a single change

### Related Issues
Fixes #<issue-number>
Relates to #<issue-number>
EOF
    
    print_status "PR template helper created"
}

# Main setup
main() {
    echo "🔧 Setting up Terraform Contribution Workflow"
    echo "============================================="
    
    setup_git_config
    install_changie
    
    if [ -d "/workspace/terraform/.git" ]; then
        setup_precommit_hooks
        create_pr_workflow
        create_contribution_checklist
        create_pr_template_helper
    else
        print_info "Terraform repository not found. Clone it first."
    fi
    
    add_contribution_aliases
    
    print_status "Contribution workflow setup complete!"
    echo ""
    echo "📋 Helper files created in /workspace/terraform-helpers/:"
    echo "  • prepare-pr.sh - Automated PR preparation script"
    echo "  • CONTRIBUTION_CHECKLIST.md - Contribution guidelines"
    echo "  • pre-commit - Git pre-commit hook (optional)"
    echo "  • pull_request_template_helper.md - PR template guide"
    echo ""
    echo "📋 Quick Start:"
    echo "  1. Create issue on GitHub first (discuss changes)"
    echo "  2. Create feature branch: git checkout -b feature/your-feature"
    echo "  3. Make changes and test locally"
    echo "  4. Run: /workspace/terraform-helpers/prepare-pr.sh"
    echo "  5. Push and create PR on GitHub"
    echo ""
    echo "Note: Helper files are kept separate from terraform fork to keep it clean for PRs"
}

main "$@"