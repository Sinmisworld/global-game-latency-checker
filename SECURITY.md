# Security Guidelines

## Before Pushing to GitHub

Always verify that sensitive files are not tracked by git:

```bash
# Check what files are staged/untracked
git status

# Verify sensitive files are ignored
git check-ignore terraform/backend.hcl terraform/terraform.tfvars
```

## Files That Should NEVER Be Committed

- `terraform/backend.hcl` - Contains S3 bucket names
- `terraform/terraform.tfvars` - May contain sensitive configuration
- `*.tfstate` and `*.tfstate.*` - Contain resource state and sensitive data
- `*.tfplan` - May contain sensitive variable values
- `*.pem`, `*.key` - SSH private keys
- `.aws/` - AWS credentials directory
- `.env` - Environment variables

## If You Accidentally Committed Sensitive Data

1. **Remove the file from git history**:
   ```bash
   git rm --cached terraform/backend.hcl
   git rm --cached terraform/terraform.tfvars
   git commit -m "Remove sensitive files"
   ```

2. **If already pushed, consider**:
   - Rotating any exposed credentials
   - Using `git filter-branch` or BFG Repo-Cleaner to remove from history
   - Creating new S3 buckets/tables with different names

## Best Practices

- Always use `.example` files as templates
- Use environment variables or AWS Secrets Manager for sensitive values
- Enable MFA on AWS accounts
- Use least-privilege IAM policies
- Regularly rotate credentials and keys
