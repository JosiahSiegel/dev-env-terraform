#!/bin/bash
# Pre-build cache layers before opening in DevContainer
# This ensures all cache layers are available for the DevContainer build

set -e

echo "Pre-building cache layers for DevContainer..."
echo "This will take 10-15 minutes on first run, but will make all future builds much faster."
echo ""

# Change to the .devcontainer directory
cd "$(dirname "$0")"

# Build each stage separately to create cache layers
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
    echo "========================================="
    echo "Building stage: $stage"
    echo "========================================="
    docker build \
        --target "$stage" \
        --tag "terraform-dev:$stage" \
        -f Dockerfile \
        . || {
            echo "Failed to build stage: $stage"
            exit 1
        }
    echo "✓ Stage $stage built successfully"
    echo ""
done

# Tag the final runtime stage as the main image
docker tag terraform-dev:runtime terraform-dev:latest

echo "========================================="
echo "Pre-build complete!"
echo "========================================="
echo ""
echo "Cache layers created:"
for stage in "${stages[@]}"; do
    echo "  ✓ terraform-dev:$stage"
done
echo ""
echo "You can now open the project in VS Code and use 'Reopen in Container'."
echo "The DevContainer build will use these cached layers for fast building."