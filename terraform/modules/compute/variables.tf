variable "project_name" {
  description = "Base name for all resources"
  type        = string
}

variable "environment" {
  description = "Environment name"
  type        = string
}

variable "region" {
  description = "AWS region for this compute instance"
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "t3.micro"
}

variable "subnet_id" {
  description = "Subnet ID where the EC2 instance will be launched"
  type        = string
}

variable "security_group_id" {
  description = "Security group ID for the EC2 instance"
  type        = string
}

variable "iam_role_name" {
  description = "Name of the IAM role to attach to the EC2 instance"
  type        = string
}

variable "data_lake_bucket_name" {
  description = "Name of the S3 bucket for latency data storage"
  type        = string
}

variable "gaming_endpoints" {
  description = "List of gaming endpoints to ping for latency measurement"
  type = list(object({
    name = string
    url  = string
  }))
}

variable "check_interval" {
  description = "Cron schedule for latency checks"
  type        = string
  default     = "0 * * * *"
}

variable "ssh_key_name" {
  description = "Optional EC2 key pair name to enable SSH access (set to null to disable SSH key auth)"
  type        = string
  default     = null
}
