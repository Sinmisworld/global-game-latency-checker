# Storage module outputs
output "data_lake_bucket_name" {
  description = "Name of the S3 bucket for latency data storage"
  value       = module.storage.data_lake_bucket_name
}

output "data_lake_bucket_arn" {
  description = "ARN of the S3 bucket for latency data storage"
  value       = module.storage.data_lake_bucket_arn
}

output "ec2_iam_role_arn" {
  description = "ARN of the IAM role for EC2 instances"
  value       = module.storage.ec2_iam_role_arn
}

output "ec2_iam_role_name" {
  description = "Name of the IAM role for EC2 instances"
  value       = module.storage.ec2_iam_role_name
}

# Networking Module Outputs - us-east-1
output "vpc_id_us_east" {
  description = "ID of the VPC in us-east-1"
  value       = module.networking_us_east.vpc_id
}

output "subnet_id_us_east" {
  description = "ID of the public subnet in us-east-1"
  value       = module.networking_us_east.public_subnet_id
}

output "security_group_id_us_east" {
  description = "ID of the security group in us-east-1"
  value       = module.networking_us_east.security_group_id
}

# Networking Module Outputs - eu-west-1
output "vpc_id_eu_west" {
  description = "ID of the VPC in eu-west-1"
  value       = module.networking_eu_west.vpc_id
}

output "subnet_id_eu_west" {
  description = "ID of the public subnet in eu-west-1"
  value       = module.networking_eu_west.public_subnet_id
}

output "security_group_id_eu_west" {
  description = "ID of the security group in eu-west-1"
  value       = module.networking_eu_west.security_group_id
}

# Networking Module Outputs - ap-southeast-1
output "vpc_id_ap_southeast" {
  description = "ID of the VPC in ap-southeast-1"
  value       = module.networking_ap_southeast.vpc_id
}

output "subnet_id_ap_southeast" {
  description = "ID of the public subnet in ap-southeast-1"
  value       = module.networking_ap_southeast.public_subnet_id
}

output "security_group_id_ap_southeast" {
  description = "ID of the security group in ap-southeast-1"
  value       = module.networking_ap_southeast.security_group_id
}

# Compute Module Outputs - us-east-1
output "instance_id_us_east" {
  description = "ID of the EC2 instance in us-east-1"
  value       = module.compute_us_east.instance_id
}

output "instance_arn_us_east" {
  description = "ARN of the EC2 instance in us-east-1"
  value       = module.compute_us_east.instance_arn
}

output "instance_public_ip_us_east" {
  description = "Public IP address of the EC2 instance in us-east-1"
  value       = module.compute_us_east.instance_public_ip
}

output "instance_private_ip_us_east" {
  description = "Private IP address of the EC2 instance in us-east-1"
  value       = module.compute_us_east.instance_private_ip
}

# Compute Module Outputs - eu-west-1
output "instance_id_eu_west" {
  description = "ID of the EC2 instance in eu-west-1"
  value       = module.compute_eu_west.instance_id
}

output "instance_arn_eu_west" {
  description = "ARN of the EC2 instance in eu-west-1"
  value       = module.compute_eu_west.instance_arn
}

output "instance_public_ip_eu_west" {
  description = "Public IP address of the EC2 instance in eu-west-1"
  value       = module.compute_eu_west.instance_public_ip
}

output "instance_private_ip_eu_west" {
  description = "Private IP address of the EC2 instance in eu-west-1"
  value       = module.compute_eu_west.instance_private_ip
}

# Compute Module Outputs - ap-southeast-1
output "instance_id_ap_southeast" {
  description = "ID of the EC2 instance in ap-southeast-1"
  value       = module.compute_ap_southeast.instance_id
}

output "instance_arn_ap_southeast" {
  description = "ARN of the EC2 instance in ap-southeast-1"
  value       = module.compute_ap_southeast.instance_arn
}

output "instance_public_ip_ap_southeast" {
  description = "Public IP address of the EC2 instance in ap-southeast-1"
  value       = module.compute_ap_southeast.instance_public_ip
}

output "instance_private_ip_ap_southeast" {
  description = "Private IP address of the EC2 instance in ap-southeast-1"
  value       = module.compute_ap_southeast.instance_private_ip
}
