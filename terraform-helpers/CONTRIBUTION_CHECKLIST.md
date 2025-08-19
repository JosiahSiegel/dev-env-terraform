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
