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

# Test aliases - Full test suite can take 30+ minutes
# tftest runs short tests with reasonable timeout
tftest() {
    cd /workspace/terraform
    echo "Running short tests (use tftest-full for complete suite)..."
    
    # Skip tests that fail on Windows-mounted filesystems
    local skip_pattern=""
    if mount | grep -q "/workspace.*9p\|/workspace.*cifs\|/workspace.*drvfs" || \
       ! (touch /workspace/.chmod_test_$$ 2>/dev/null && chmod 000 /workspace/.chmod_test_$$ 2>/dev/null && rm -f /workspace/.chmod_test_$$ 2>/dev/null); then
        echo "⚠️  Detected Windows filesystem - skipping permission-based tests"
        skip_pattern="TestFileExists"
    fi
    
    local test_cmd="go test -short -timeout 10m"
    if [ -n "$skip_pattern" ]; then
        test_cmd="$test_cmd -skip $skip_pattern"
    fi
    
    if $test_cmd ./... 2>&1; then
        echo "✅ Tests completed successfully!"
        return 0
    else
        local exit_code=$?
        if [ $exit_code -eq 124 ]; then
            echo "⏱️  Tests timed out after 10 minutes. Use tftest-quick for faster results."
        else
            echo "❌ Tests failed with exit code: $exit_code"
        fi
        return $exit_code
    fi
}

tftest-full() {
    cd /workspace/terraform
    echo "Running FULL test suite (this may take 30+ minutes)..."
    if go test -v ./... 2>&1; then
        echo "✅ All tests passed!"
        return 0
    else
        echo "❌ Some tests failed"
        return 1
    fi
}

tftest-quick() {
    cd /workspace/terraform
    echo "Running quick core tests..."
    if go test -short -timeout 2m ./internal/terraform ./internal/command ./internal/states 2>&1; then
        echo "✅ Quick tests completed successfully!"
        return 0
    else
        local exit_code=$?
        if [ $exit_code -eq 124 ]; then
            echo "⏱️  Tests timed out. Try testing individual packages."
        else
            echo "❌ Tests failed with exit code: $exit_code"
        fi
        return $exit_code
    fi
}

alias tftest-race='cd /workspace/terraform && echo "Running race detection tests..." && go test -race -short -timeout 10m ./...'
alias tftest-short='cd /workspace/terraform && go test -short -timeout 5m ./...'
alias tftest-pkg='cd /workspace/terraform && go test -v -timeout 5m'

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
  tftest      - Run short tests with 10m timeout (recommended)
  tftest-quick- Run core tests only (2m - fastest)
  tftest-full - Run ALL tests (30+ minutes)
  tftest-race - Run tests with race detection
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
export -f tftest
export -f tftest-full
export -f tftest-quick