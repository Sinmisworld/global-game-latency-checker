variable "project_name" {
  description = "Base name for all resources. Used for naming conventions."
  type        = string
  default     = "game-latency-checker"
}

variable "environment" {
  description = "Environment name (e.g., dev, staging, prod)"
  type        = string
  default     = "prod"
}

variable "regions" {
  description = "Map of region aliases to AWS region names"
  type = map(string)
  default = {
    us_east      = "us-east-1"
    eu_west      = "eu-west-1"
    ap_southeast = "ap-southeast-1"
  }
}

variable "instance_type" {
  description = "EC2 instance type for latency checker instances"
  type        = string
  default     = "t3.micro"
}

variable "gaming_endpoints" {
  description = "List of gaming endpoints to ping for latency measurement"
  type = list(object({
    name = string
    url  = string
  }))
  default = [
    {
      name = "Riot NA"
      url  = "104.160.131.1"
    },
    {
      name = "Fortnite NA"
      url  = "18.88.1.126"
    },
    {
      name = "EA FC"
      url  = "92.123.173.240"
    }
  ]
}

variable "check_interval" {
  description = "Cron schedule for latency checks (default: hourly at minute 0)"
  type        = string
  default     = "0 * * * *"
}

variable "backend_bucket_name" {
  description = "S3 bucket name for Terraform state storage"
  type        = string
}

variable "backend_dynamodb_table" {
  description = "DynamoDB table name for Terraform state locking"
  type        = string
  default     = "terraform-state-lock"
}

variable "data_lake_bucket_name" {
  description = "S3 bucket name for latency data storage (data lake)"
  type        = string
}

variable "vpc_cidrs" {
  description = "Map of region aliases to VPC CIDR blocks"
  type = map(string)
  default = {
    us_east      = "10.0.0.0/16"
    eu_west      = "10.1.0.0/16"
    ap_southeast = "10.2.0.0/16"
  }
}

variable "public_subnet_cidrs" {
  description = "Map of region aliases to public subnet CIDR blocks"
  type = map(string)
  default = {
    us_east      = "10.0.1.0/24"
    eu_west      = "10.1.1.0/24"
    ap_southeast = "10.2.1.0/24"
  }
}

variable "enable_s3_versioning" {
  description = "Enable versioning on S3 buckets"
  type        = bool
  default     = true
}

variable "enable_s3_encryption" {
  description = "Enable encryption on S3 buckets"
  type        = bool
  default     = true
}

variable "s3_encryption_key_id" {
  description = "KMS key ID for S3 encryption (optional, uses AWS managed key if not provided)"
  type        = string
  default     = null
}

variable "ssh_key_name" {
  description = "Optional EC2 key pair name to enable SSH access. If provided, instances will be launched with this key."
  type        = string
  default     = null
}

variable "ssh_public_key" {
  description = "Optional SSH public key material. If provided (and ssh_key_name is set), Terraform will create the EC2 key pair."
  type        = string
  default     = null
}
