output "instance_id" {
  description = "ID of the EC2 instance"
  value       = aws_instance.latency_checker.id
}

output "instance_arn" {
  description = "ARN of the EC2 instance"
  value       = aws_instance.latency_checker.arn
}

output "instance_public_ip" {
  description = "Public IP address of the EC2 instance"
  value       = aws_instance.latency_checker.public_ip
}

output "instance_private_ip" {
  description = "Private IP address of the EC2 instance"
  value       = aws_instance.latency_checker.private_ip
}

output "iam_instance_profile_name" {
  description = "Name of the IAM instance profile"
  value       = aws_iam_instance_profile.ec2_latency_checker.name
}
