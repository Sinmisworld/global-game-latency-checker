# S3 data lake bucket for latency reports
resource "aws_s3_bucket" "data_lake" {
  bucket = var.data_lake_bucket_name

  tags = {
    Name        = "${var.project_name}-data-lake-${var.environment}"
    Description = "Data lake bucket for latency checker reports"
  }
}

# S3 bucket versioning (optional)
resource "aws_s3_bucket_versioning" "data_lake" {
  count  = var.enable_versioning ? 1 : 0
  bucket = aws_s3_bucket.data_lake.id

  versioning_configuration {
    status = "Enabled"
  }
}

# S3 bucket encryption
resource "aws_s3_bucket_server_side_encryption_configuration" "data_lake" {
  count  = var.enable_encryption ? 1 : 0
  bucket = aws_s3_bucket.data_lake.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm     = var.s3_encryption_key_id != null ? "aws:kms" : "AES256"
      kms_master_key_id = var.s3_encryption_key_id
    }
    bucket_key_enabled = var.s3_encryption_key_id != null ? true : false
  }
}

# Block public access to S3 bucket
resource "aws_s3_bucket_public_access_block" "data_lake" {
  bucket = aws_s3_bucket.data_lake.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# IAM policy for EC2 instances to write to S3
resource "aws_iam_policy" "ec2_s3_write" {
  name        = "${var.project_name}-ec2-s3-write-${var.environment}"
  description = "Policy allowing EC2 instances to write latency reports to S3 data lake"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "s3:PutObject",
          "s3:PutObjectAcl"
        ]
        Resource = "${aws_s3_bucket.data_lake.arn}/*"
      },
      {
        Effect = "Allow"
        Action = [
          "s3:ListBucket"
        ]
        Resource = aws_s3_bucket.data_lake.arn
      }
    ]
  })

  tags = {
    Name = "${var.project_name}-ec2-s3-write-policy-${var.environment}"
  }
}

# IAM role for EC2 instances
resource "aws_iam_role" "ec2_latency_checker" {
  name = "${var.project_name}-ec2-latency-checker-role-${var.environment}"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "ec2.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })

  tags = {
    Name = "${var.project_name}-ec2-latency-checker-role-${var.environment}"
  }
}

# Attach S3 write policy to EC2 role
resource "aws_iam_role_policy_attachment" "ec2_s3_write" {
  role       = aws_iam_role.ec2_latency_checker.name
  policy_arn = aws_iam_policy.ec2_s3_write.arn
}

# Attach SSM policy for EC2 Instance Connect
resource "aws_iam_role_policy_attachment" "ec2_ssm" {
  role       = aws_iam_role.ec2_latency_checker.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}
