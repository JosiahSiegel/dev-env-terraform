#!/bin/bash
# Terraform development aliases with proper fallbacks

# Function to ensure terraform binary exists
ensure_terraform() {
    # Check multiple possible locations for terraform binary
    if [ -f "/workspace/.artifacts/bin/terraform" ]; then
        echo "/workspace/.artifacts/bin/terraform"
    elif [ -f "/workspace/terraform/terraform" ]; then
        echo "/workspace/terraform/terraform"
    elif [ -f "/workspace/terraform/bin/terraform" ]; then
        echo "/workspace/terraform/bin/terraform"
    elif command -v terraform &> /dev/null; then
        echo "terraform"
    else
        # Build it if not found
        echo "Building Terraform..." >&2
        (cd /workspace/terraform && go build -o terraform . 2>/dev/null)
        if [ -f "/workspace/terraform/terraform" ]; then
            echo "/workspace/terraform/terraform"
        else
            echo "terraform"  # Fallback to system terraform
        fi
    fi
}

# Terraform aliases
alias tf='$(ensure_terraform)'
alias tfdev='TF_LOG=DEBUG $(ensure_terraform)'
alias tftrace='TF_LOG=TRACE $(ensure_terraform)'

# Test aliases that actually work
alias tftest='cd /workspace/terraform && go test -v ./...'
alias tftest-race='cd /workspace/terraform && go test -race ./...'
alias tftest-short='cd /workspace/terraform && go test -short ./...'
alias tftest-pkg='cd /workspace/terraform && go test -v'

# Build aliases
alias tfbuild='cd /workspace/terraform && go build -o terraform .'
alias tfinstall='cd /workspace/terraform && go install .'
alias tfdebug='cd /workspace/terraform && go build -gcflags="all=-N -l" -o terraform-debug .'

# Check aliases
alias tfcheck='cd /workspace/terraform && make fmtcheck && make vetcheck'
alias tffmt='cd /workspace/terraform && make fmtcheck'
alias tfvet='cd /workspace/terraform && make vetcheck'
alias tfstatic='cd /workspace/terraform && make staticcheck'

# Generate aliases
alias tfgen='cd /workspace/terraform && make generate'
alias tfproto='cd /workspace/terraform && make protobuf'

# Quick navigation
alias cdtf='cd /workspace/terraform'
alias cdws='cd /workspace'
alias cddev='cd /workspace/.devcontainer'

# Help function
tfhelp() {
    cat << EOF
Terraform Development Commands:
  tf          - Run terraform (builds if needed)
  tfdev       - Run terraform with DEBUG logging
  tftrace     - Run terraform with TRACE logging
  
Testing:
  tftest      - Run all tests with verbose output
  tftest-race - Run tests with race detection
  tftest-short- Run only short tests
  tftest-pkg  - Run tests in current package
  
Building:
  tfbuild     - Build terraform binary
  tfinstall   - Install terraform to GOPATH/bin
  tfdebug     - Build debug version with symbols
  
Checking:
  tfcheck     - Run format and vet checks
  tffmt       - Check formatting
  tfvet       - Run go vet
  tfstatic    - Run static analysis
  
Generation:
  tfgen       - Run code generation
  tfproto     - Generate protobuf files
  
Navigation:
  cdtf        - Go to terraform source
  cdws        - Go to workspace root
  cddev       - Go to devcontainer config
EOF
}

# Export functions so they're available in subshells
export -f ensure_terraform