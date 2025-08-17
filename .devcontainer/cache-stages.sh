#!/bin/bash
# Script to build and cache all Docker stages for faster rebuilds
# Run this after making Dockerfile changes to pre-cache all stages

set -e

echo "Building and caching all Docker stages..."
echo "This ensures future rebuilds can use cached layers even after changes."
echo ""

# Change to the .devcontainer directory
cd "$(dirname "$0")"

# Array of stages in order
stages=(
    "base-tools"
    "go-tools"
    "protobuf-tools"
    "terraform-tools"
    "cloud-tools"
    "hashicorp-tools"
    "testing-tools"
    "runtime"
)

# Build each stage and tag it
for stage in "${stages[@]}"; do
    echo "========================================="
    echo "Building and tagging stage: $stage"
    echo "========================================="
    
    # Build with cache-from for all previous stages
    cache_from_args=""
    for prev_stage in "${stages[@]}"; do
        cache_from_args="$cache_from_args --cache-from terraform-dev:$prev_stage"
        if [ "$prev_stage" == "$stage" ]; then
            break
        fi
    done
    
    docker build \
        --target "$stage" \
        --tag "terraform-dev:$stage" \
        $cache_from_args \
        -f Dockerfile \
        . || {
            echo "Failed to build stage: $stage"
            exit 1
        }
    
    echo "✓ Stage $stage built and tagged"
    echo ""
done

# Tag the final runtime stage as latest
docker tag terraform-dev:runtime terraform-dev:latest

echo "========================================="
echo "All stages cached successfully!"
echo "========================================="
echo ""
echo "Tagged images:"
docker images | grep terraform-dev | head -10
echo ""
echo "These cache layers will be used for future builds."
echo "To use in docker-compose, add these to cache_from in docker-compose.yml"