variable "project_name" {
  description = "Base name for all resources"
  type        = string
}

variable "environment" {
  description = "Environment name"
  type        = string
}

variable "backend_bucket_name" {
  description = "Name of the S3 bucket for Terraform state storage"
  type        = string
}

variable "data_lake_bucket_name" {
  description = "Name of the S3 bucket for latency data"
  type        = string
}

variable "backend_dynamodb_table" {
  description = "Name of the DynamoDB table for Terraform state locking"
  type        = string
}

variable "enable_versioning" {
  description = "Enable versioning on S3 buckets"
  type        = bool
  default     = true
}

variable "enable_encryption" {
  description = "Enable encryption on S3 buckets"
  type        = bool
  default     = true
}

variable "s3_encryption_key_id" {
  description = "KMS key ID for S3 encryption (optional)"
  type        = string
  default     = null
}
