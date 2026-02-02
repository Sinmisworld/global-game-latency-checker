# Global Game Latency Checker

A multi-region AWS infrastructure project that measures network latency to gaming endpoints from different geographic locations. This project demonstrates advanced Infrastructure as Code practices, multi-region deployments, and automated monitoring using Terraform and Python.

## Project Overview

The goal was to build a distributed system that could measure network latency to gaming servers from multiple AWS regions simultaneously. Each region runs an EC2 instance that periodically pings configured gaming endpoints using ICMP and uploads the results to a centralized S3 data lake. This architecture allows for geographic comparison of latency metrics, which is valuable for understanding network performance across different regions.

The infrastructure is fully automated through Terraform, using a modular design that separates concerns into storage, networking, and compute modules. This approach makes the codebase maintainable and allows for easy expansion to additional regions or endpoints.

## Technical Skills Demonstrated

**Infrastructure as Code with Terraform**
- Multi-region deployment using provider aliases
- Modular architecture with reusable modules (storage, networking, compute)
- Remote state management with S3 backend and DynamoDB state locking
- Variable-driven configuration for flexibility

**AWS Services Integration**
- EC2 instances with IAM instance profiles for secure S3 access
- VPC networking with public subnets, internet gateways, and security groups
- S3 buckets with versioning, encryption, and public access blocking
- DynamoDB for state locking
- Systems Manager (SSM) for secure instance access

**Python Automation**
- Subprocess execution for ICMP ping operations
- Boto3 integration for S3 uploads
- JSON report generation with structured data
- Error handling and logging

**DevOps Practices**
- User data scripts for EC2 instance bootstrapping
- Cron job configuration for scheduled tasks
- Centralized logging
- Security best practices (no hardcoded credentials)

## Architecture

The infrastructure spans three AWS regions:
- **us-east-1** (N. Virginia): US East region
- **eu-west-1** (Ireland): European region  
- **ap-southeast-1** (Singapore): Asia-Pacific region

Each region contains:
- A dedicated VPC with public subnet
- An EC2 instance running the latency checker script
- Security groups configured for ICMP, SSH, and outbound traffic

All regions write to a centralized S3 data lake bucket in us-east-1, which stores latency reports organized by region and date. The reports are structured as JSON files with timestamps, region metadata, and latency measurements for each endpoint.

## Setup Instructions

### Prerequisites

- AWS CLI configured with appropriate credentials
- Terraform >= 1.0
- Python 3 (for local development/testing)

### Initial Setup

1. **Create S3 Backend Bucket and DynamoDB Table**

   Before running Terraform, create the S3 bucket and DynamoDB table for state management:

   ```bash
   # Create S3 bucket for Terraform state
   aws s3api create-bucket \
     --bucket your-terraform-state-bucket-name \
     --region us-east-1

   # Create DynamoDB table for state locking
   aws dynamodb create-table \
     --table-name your-terraform-state-lock-table-name \
     --attribute-definitions AttributeName=LockID,AttributeType=S \
     --key-schema AttributeName=LockID,KeyType=HASH \
     --billing-mode PAY_PER_REQUEST \
     --region us-east-1
   ```

2. **Configure Backend**

   Copy the example backend configuration and update with your values:

   ```bash
   cp terraform/backend.hcl.example terraform/backend.hcl
   # Edit backend.hcl with your bucket and table names
   ```

3. **Configure Variables**

   Copy the example variables file and update with your values:

   ```bash
   cp terraform/terraform.tfvars.example terraform/terraform.tfvars
   # Edit terraform.tfvars with your bucket names and configuration
   ```

4. **Initialize and Deploy**

   ```bash
   cd terraform
   terraform init -backend-config=backend.hcl
   terraform plan
   terraform apply
   ```

### Configuration

**Gaming Endpoints**

Edit `terraform/variables.tf` to modify the gaming endpoints that are pinged. The default configuration includes:

- Riot NA: `104.160.131.1`
- Fortnite NA: `18.88.1.126`
- EA FC: `92.123.173.240`

**Cron Schedule**

Modify `check_interval` in `terraform.tfvars` to change how frequently latency checks run:

- `"* * * * *"` - Every minute
- `"0 * * * *"` - Every hour
- `"0 */6 * * *"` - Every 6 hours

### Viewing Results

After deployment, view instance information:

```bash
terraform output
```

Latency reports are stored in the S3 data lake bucket with the following structure:

```
{region}/{year}/{month}/{day}/{timestamp}-{region}.json
```

Example: `us-east-1/2024/01/15/20240115T143022-us-east-1.json`

### Accessing Instances

Instances can be accessed via:

- **EC2 Instance Connect** (recommended): Uses AWS Systems Manager, no SSH keys needed
- **SSH**: If `ssh_key_name` is configured in `terraform.tfvars`

### Cleanup

To destroy all resources:

```bash
cd terraform
terraform destroy
```

Note: If S3 versioning is enabled, you may need to manually delete object versions before the bucket can be deleted.

## Security

⚠️ **Important**: Never commit sensitive files to version control:

- `backend.hcl` - Contains bucket names
- `terraform.tfvars` - May contain sensitive configuration
- `*.tfstate` - Contains resource state and may contain sensitive data
- `*.pem`, `*.key` - SSH private keys

These files are excluded via `.gitignore`. Always use the `.example` files as templates.

See `SECURITY.md` for more detailed security guidelines.

## Challenges and Solutions

**Multi-Region Provider Configuration**

Initially, I struggled with understanding how to deploy resources across multiple regions in a single Terraform configuration. The solution was using provider aliases, which allow you to define multiple provider configurations with different regions. By passing these aliased providers to modules via the `providers` block, each module can target a specific region while sharing the same codebase.

**EC2 Instance Access**

Getting EC2 Instance Connect to work was more challenging than expected. The instances weren't registering with Systems Manager, which prevented access. After investigating, I discovered that the `AmazonSSMManagedInstanceCore` IAM policy needed to be attached to the EC2 role, and the SSM agent needed to be explicitly installed and started in the user_data script. The Amazon Linux 2023 AMI doesn't always have the agent running by default, so adding `systemctl enable --now amazon-ssm-agent` to the bootstrap script resolved the issue.

**S3 Bucket Deletion with Versioning**

When trying to destroy the infrastructure, Terraform failed to delete the S3 data lake bucket because versioning was enabled and there were object versions present. I learned that S3 buckets with versioning require all object versions and delete markers to be removed before the bucket can be deleted. I disabled versioning in the configuration for future deployments, but for existing buckets, I had to use AWS CLI commands to recursively delete all versions before Terraform could complete the destruction.

**ICMP Ping Implementation**

Switching from HTTP-based latency checks to ICMP ping required rethinking the approach. The original plan used HTTP requests, but ICMP provides more accurate network-level latency measurements. Implementing this meant parsing the output of the system `ping` command, handling various error cases (host unreachable, timeouts, packet loss), and extracting RTT values from the command output. The key was using Python's `subprocess` module with proper error handling and output parsing to reliably extract latency measurements.

**User Data Script Reliability**

The user_data script initially had issues with commands failing silently or not completing. I learned that using `set -e` causes the script to exit on any error, which can be problematic when some commands might fail but aren't critical. The solution was to use `|| true` for optional commands and ensure proper error redirection. Also, explicitly installing and starting services like `cronie` and `amazon-ssm-agent` rather than assuming they're already running made the script more reliable across different AMI versions.

## License

MIT
