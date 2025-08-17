#!/bin/bash
# Fast Generate Wrapper - Optimized make generate command
# Uses Context7 Go optimization techniques for maximum performance

set -e

# Check if we're in the Terraform directory
if [ ! -f "go.mod" ] || [ ! -f "Makefile" ]; then
    if [ -d "/workspace/terraform" ]; then
        cd /workspace/terraform
    else
        echo "Error: Not in a Go project with Makefile"
        exit 1
    fi
fi

# Run the optimization script with bash to avoid permission issues
if [ -f "/workspace/.devcontainer/scripts/optimize-go-generate.sh" ]; then
    # Use bash to run the script directly, avoiding execute permission issues
    exec bash /workspace/.devcontainer/scripts/optimize-go-generate.sh "$@"
else
    # Fallback to basic optimized generation
    export GOMAXPROCS=8
    export GOGC=200
    export GOMEMLIMIT=4GiB
    export GOCACHE="/workspace/.cache/go-build"
    export GOMODCACHE="/go/pkg/mod"
    export CGO_ENABLED=0
    
    echo "Running make generate with basic optimizations..."
    make generate
fi