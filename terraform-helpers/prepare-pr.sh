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
