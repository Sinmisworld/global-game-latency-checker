# Global Game Latency Checker

A multi-region AWS infrastructure project that measures network latency to gaming endpoints from different geographic locations. This project demonstrates advanced Infrastructure as Code practices, multi-region deployments, and automated monitoring using Terraform and Python.

## Project Overview

The goal was to build a distributed system that could measure network latency to gaming servers from multiple AWS regions simultaneously. Each region runs an EC2 instance that periodically pings configured gaming endpoints using ICMP and uploads the results to a centralized S3 data lake. This architecture allows for geographic comparison of latency metrics, which is valuable for understanding network performance across different regions.

The infrastructure is fully automated through Terraform, using a modular design that separates concerns into storage, networking, and compute modules. This approach makes the codebase maintainable and allows for easy expansion to additional regions or endpoints.

## Problem Statement

The core problem was measuring network latency to gaming servers from different geographic locations to understand how network performance varies by region. Traditional single-location monitoring doesn't provide the geographic context needed to make informed decisions about server selection or network optimization. 

The solution needed to:
- Run continuously from multiple geographic locations
- Collect and store latency data in a centralized location for analysis
- Be fully automated and reproducible
- Scale easily to additional regions or endpoints
- Operate securely without hardcoded credentials

## Design Decisions and Trade-offs

### Infrastructure as Code: Terraform vs CloudFormation vs Pulumi

**Choice: Terraform**

Terraform was chosen for its declarative syntax, strong multi-cloud support, and excellent state management. The HCL (HashiCorp Configuration Language) is more readable than CloudFormation's JSON/YAML, and Terraform's provider ecosystem makes it easier to work with multiple AWS services. 

**Trade-off**: CloudFormation is native to AWS and integrates better with AWS services, but Terraform's syntax and state management capabilities outweighed this benefit. Pulumi offers programming language flexibility but adds complexity that wasn't necessary for this project.

### Compute: EC2 vs Lambda

**Choice: EC2 instances**

EC2 was chosen over Lambda for several reasons:
- **ICMP Support**: Lambda functions run in a VPC but don't have direct ICMP support, which is essential for accurate network-level latency measurements
- **Persistent State**: EC2 instances can maintain persistent connections and state, making cron-based scheduling straightforward
- **Cost Efficiency**: For continuous monitoring (every minute), EC2 t3.micro instances are more cost-effective than Lambda invocations
- **Flexibility**: EC2 allows for custom scripts, package installations, and easier debugging

**Trade-off**: Lambda would eliminate server management and provide better scalability, but the ICMP limitation and cost at high frequency made EC2 the better choice. Lambda also has a 15-minute execution limit, which could be problematic for complex operations.

### Storage: S3 vs DynamoDB vs RDS

**Choice: S3 Data Lake**

S3 was chosen as the data lake because:
- **Cost**: S3 is extremely cost-effective for storing large volumes of JSON reports
- **Scalability**: Automatically scales to any volume of data without provisioning
- **Query Flexibility**: Data can be analyzed with Athena, Spark, or downloaded for custom analysis
- **Date Partitioning**: The folder structure (`region/year/month/day/`) enables efficient querying and lifecycle policies

**Trade-off**: DynamoDB would provide faster queries and better for real-time dashboards, but it's more expensive and requires schema design. RDS would add unnecessary complexity and cost for simple JSON storage. S3's eventual consistency and query latency are acceptable trade-offs for this use case.

### Network Protocol: ICMP vs HTTP

**Choice: ICMP Ping**

ICMP ping was chosen over HTTP-based latency checks because:
- **Network-Level Accuracy**: ICMP measures true network latency without application-layer overhead
- **Simplicity**: No need to handle HTTP headers, SSL/TLS, or application-specific logic
- **Standard Tool**: The `ping` command is universally available and well-understood
- **Lower Overhead**: ICMP packets are smaller and don't require full TCP handshakes

**Trade-off**: HTTP checks would provide application-layer latency (more realistic for actual game connections), but ICMP gives a cleaner view of network performance. Some gaming endpoints may block ICMP, but for this project, the gaming IPs used support ICMP.

### Multi-Region Architecture

**Choice: Deploy identical infrastructure in 3 regions**

A multi-region approach was chosen to:
- **Geographic Diversity**: Measure latency from different continents (US, Europe, Asia-Pacific)
- **Comparative Analysis**: Enable side-by-side comparison of latency from different regions
- **Redundancy**: If one region fails, others continue collecting data

**Trade-off**: This increases cost (3x compute resources) and complexity (managing multiple regions), but the geographic insights justify the added expense. A single-region deployment would be simpler but wouldn't solve the core problem.

### Terraform Modules: Modular vs Monolithic

**Choice: Modular architecture (storage, networking, compute modules)**

A modular design was chosen because:
- **Reusability**: Each region uses the same networking and compute modules with different providers
- **Maintainability**: Changes to one module don't affect others
- **Testability**: Modules can be tested independently
- **Clarity**: Clear separation of concerns makes the codebase easier to understand

**Trade-off**: Modular design adds some complexity (more files, module calls) compared to a monolithic configuration, but the benefits in maintainability and reusability far outweigh this. The initial setup is slightly more complex, but future changes are much easier.

### State Management: S3 Backend vs Local State

**Choice: S3 backend with DynamoDB locking**

Remote state management was chosen because:
- **Team Collaboration**: Multiple developers can work on the same infrastructure
- **State Safety**: State is stored remotely and versioned
- **Locking**: DynamoDB prevents concurrent modifications that could corrupt state
- **Backup**: S3 provides automatic versioning and durability

**Trade-off**: Local state is simpler and faster, but doesn't support team collaboration or provide state protection. The S3 backend adds setup complexity (pre-creating bucket and table) but is essential for production use.

### Security: IAM Instance Profiles vs Access Keys

**Choice: IAM instance profiles**

IAM instance profiles were chosen because:
- **No Hardcoded Credentials**: Credentials are automatically rotated by AWS
- **Least Privilege**: Each instance only gets the permissions it needs
- **Auditability**: All access is logged in CloudTrail
- **Best Practice**: AWS-recommended approach for EC2 access

**Trade-off**: Access keys would be simpler to implement but create security risks (key rotation, exposure, broader permissions). The IAM approach requires more setup but is significantly more secure.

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
