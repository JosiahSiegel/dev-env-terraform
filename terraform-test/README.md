# Terraform Test Directory

This directory is used for debugging Terraform with VS Code.

## Setup

The directory will be automatically initialized when you use the debugging configurations in VS Code.

## Files

- `main.tf` - Simple test configuration with a null resource
- `.terraform.lock.hcl` - Dependency lock file (created after init)
- `terraform.tfstate` - State file (created after apply)

## Debugging

Use VS Code's Run and Debug panel (F5) with these configurations:

1. **Debug Terraform Version** - Simple test that just runs `terraform version`
2. **Debug Terraform Plan (test dir)** - Runs `terraform plan` in this directory
3. **Debug Terraform Init (test dir)** - Runs `terraform init` in this directory
4. **Debug Terraform Apply (test dir)** - Runs `terraform apply` in this directory

The first time you debug with the test directory, it will automatically run `terraform init` if needed.

## Troubleshooting

If you get dependency lock file errors:

1. Delete `.terraform.lock.hcl` and `.terraform/` directory
2. Run the "Init Test Directory" task from VS Code
3. Or manually run: `cd /workspace/terraform-test && /workspace/terraform/terraform init`