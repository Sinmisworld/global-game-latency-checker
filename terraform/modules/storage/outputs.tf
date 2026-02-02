output "data_lake_bucket_name" {
  description = "Name of the S3 bucket for latency data storage"
  value       = aws_s3_bucket.data_lake.id
}

output "data_lake_bucket_arn" {
  description = "ARN of the S3 bucket for latency data storage"
  value       = aws_s3_bucket.data_lake.arn
}

output "ec2_iam_role_arn" {
  description = "ARN of the IAM role for EC2 instances"
  value       = aws_iam_role.ec2_latency_checker.arn
}

output "ec2_iam_role_name" {
  description = "Name of the IAM role for EC2 instances"
  value       = aws_iam_role.ec2_latency_checker.name
}

output "ec2_s3_write_policy_arn" {
  description = "ARN of the IAM policy for S3 write access"
  value       = aws_iam_policy.ec2_s3_write.arn
}
