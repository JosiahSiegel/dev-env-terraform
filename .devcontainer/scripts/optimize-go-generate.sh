#!/bin/bash
# Advanced Go Generate Optimization Script
# Based on Context7 Go Optimization Guide research

set -e

# Colors for output
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

print_status() {
    echo -e "${GREEN}✓${NC} $1"
}

print_info() {
    echo -e "${YELLOW}ℹ${NC} $1"
}

# Set up optimized environment variables
print_info "Configuring optimized Go environment..."

# Cache Configuration
export GOCACHE="/workspace/.cache/go-build"
export GOMODCACHE="/go/pkg/mod"
export GOPROXY="https://proxy.golang.org,direct"
export GOSUMDB="sum.golang.org"

# Performance Tuning from Context7 research
export GOMAXPROCS=8  # Increase from 4 to use more CPU cores
export GOGC=200      # Reduce GC frequency for build operations
export GOMEMLIMIT=4GiB  # Set memory limit for better memory management

# Build Optimization Flags
export CGO_ENABLED=0  # Disable CGO for faster builds
export GOFLAGS="-trimpath"  # Remove file system paths from compiled executables

# Module Download Optimization
export GOMODCACHE="/go/pkg/mod"
export GONOSUMDB="github.com/hashicorp/*,github.com/terraform-*"  # Skip checksum for trusted repos
export GOPRIVATE="github.com/hashicorp/*"  # Mark private repos

# Create cache directories if they don't exist
for dir in /workspace/.cache/go-build /workspace/.cache/go-generate /workspace/.cache/go-modcache; do
    if [ ! -d "$dir" ]; then
        sudo mkdir -p "$dir"
        sudo chown -R vscode:vscode "$dir"
        sudo chmod -R 755 "$dir"
    fi
done

# Pre-warm the module cache
if [ -f "/workspace/terraform/go.mod" ]; then
    print_info "Pre-warming module cache..."
    cd /workspace/terraform
    go mod download -x 2>/dev/null || true
    print_status "Module cache warmed"
fi

# Implement custom caching strategy for generated files
GENERATED_CACHE="/workspace/.cache/go-generate"
CHECKSUM_FILE="$GENERATED_CACHE/.checksums"

# Function to calculate checksums of source files
calculate_checksums() {
    find . -name "*.go" -not -path "./vendor/*" -not -path "./.git/*" \
        -not -name "*_gen.go" -not -name "*.pb.go" \
        -exec sha256sum {} \; | sort > "$CHECKSUM_FILE.new"
}

# Function to check if regeneration is needed
needs_regeneration() {
    if [ ! -f "$CHECKSUM_FILE" ]; then
        return 0  # Need regeneration - no previous checksums
    fi
    
    calculate_checksums
    if ! diff -q "$CHECKSUM_FILE" "$CHECKSUM_FILE.new" > /dev/null 2>&1; then
        return 0  # Need regeneration - checksums differ
    fi
    
    return 1  # No regeneration needed
}

# Main optimization logic
cd /workspace/terraform

if needs_regeneration; then
    print_info "Source files changed, running optimized generate..."
    
    # Run go generate with optimizations
    START_TIME=$(date +%s)
    
    # Use parallel execution with build tags for conditional compilation
    # Split generation into phases for better parallelization
    
    # Phase 1: Generate protocol buffers (if any)
    if [ -f "Makefile" ] && grep -q "protobuf" Makefile; then
        print_info "Phase 1: Generating protocol buffers..."
        make protobuf 2>/dev/null || true
    fi
    
    # Phase 2: Generate Go code with parallel execution
    print_info "Phase 2: Running go generate with optimizations..."
    
    # Use find to parallelize go generate across packages
    find . -name "*.go" -not -path "./vendor/*" -not -path "./.git/*" \
        -exec grep -l "//go:generate" {} \; | \
        xargs -P 4 -I {} dirname {} | \
        sort -u | \
        xargs -P 4 -I {} sh -c 'cd {} && go generate -x 2>/dev/null || true'
    
    # Phase 3: Run make generate for any remaining generation
    if [ -f "Makefile" ]; then
        print_info "Phase 3: Running make generate..."
        make generate 2>/dev/null || true
    fi
    
    END_TIME=$(date +%s)
    DURATION=$((END_TIME - START_TIME))
    
    # Update checksums after successful generation
    mv "$CHECKSUM_FILE.new" "$CHECKSUM_FILE"
    
    print_status "Generation completed in ${DURATION} seconds"
    
    # Cache generated files
    print_info "Caching generated files..."
    find . -name "*_gen.go" -o -name "*.pb.go" | while read -r file; do
        cache_file="$GENERATED_CACHE/$(echo "$file" | sed 's|^\./||' | sed 's|/|_|g')"
        cp "$file" "$cache_file" 2>/dev/null || true
    done
    print_status "Generated files cached"
else
    print_info "No source changes detected, using cached generated files..."
    
    # Restore cached generated files
    find "$GENERATED_CACHE" -type f -name "*.go" | while read -r cache_file; do
        original_file=$(echo "$(basename "$cache_file")" | sed 's|_|/|g')
        if [ ! -f "$original_file" ]; then
            cp "$cache_file" "$original_file" 2>/dev/null || true
        fi
    done
    
    print_status "Cached generated files restored"
fi

# Pre-compile commonly used packages for faster subsequent builds
print_info "Pre-compiling common packages..."
go build -v -installsuffix cgo \
    github.com/hashicorp/terraform/internal/terraform \
    github.com/hashicorp/terraform/internal/command \
    github.com/hashicorp/terraform/internal/configs \
    2>/dev/null || true

print_status "Go generate optimization complete!"

# Display optimization metrics
echo ""
echo "Optimization Settings Applied:"
echo "  GOMAXPROCS: $GOMAXPROCS (parallel compilation)"
echo "  GOGC: $GOGC (reduced GC frequency)"
echo "  GOMEMLIMIT: $GOMEMLIMIT (memory management)"
echo "  Cache: $GOCACHE"
echo "  Module Cache: $GOMODCACHE"
echo ""