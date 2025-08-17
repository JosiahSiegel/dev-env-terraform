#!/bin/bash
# Build script for optimized multi-stage Dockerfile
# This script builds each stage separately for better caching

set -e

echo "Building optimized Terraform DevContainer with multi-stage caching..."

# Build each stage separately to maximize cache reuse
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

for stage in "${stages[@]}"; do
    echo "Building stage: $stage"
    docker build \
        --target "$stage" \
        --tag "terraform-dev:$stage" \
        --cache-from "terraform-dev:$stage" \
        -f Dockerfile.optimized \
        .
done

# Tag the final runtime stage as the main image
docker tag terraform-dev:runtime terraform-dev:latest

echo "Build complete! Image tagged as terraform-dev:latest"
echo ""
echo "Cache layers created for:"
for stage in "${stages[@]}"; do
    echo "  - terraform-dev:$stage"
done
echo ""
echo "These cache layers will speed up future builds significantly."