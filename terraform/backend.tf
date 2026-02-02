# S3 backend with DynamoDB state locking
# Configure via backend.hcl or CLI flags during terraform init
terraform {
  backend "s3" {
  }
}
