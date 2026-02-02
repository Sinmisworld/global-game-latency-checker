# Optional EC2 key pair for SSH access
resource "aws_key_pair" "latency_checker" {
  count = var.ssh_key_name != null && var.ssh_public_key != null ? 1 : 0

  key_name   = var.ssh_key_name
  public_key = var.ssh_public_key
}

