# IAM instance profile for EC2
resource "aws_iam_instance_profile" "ec2_latency_checker" {
  name = "${var.project_name}-ec2-instance-profile-${var.region}-${var.environment}"
  role = var.iam_role_name

  tags = {
    Name = "${var.project_name}-ec2-instance-profile-${var.region}-${var.environment}"
  }
}

# Get latest Amazon Linux 2023 AMI
data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-*-x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

locals {
  endpoints_json = jsonencode(var.gaming_endpoints)

  user_data = <<-EOF
#!/bin/bash
set -e

LOG=/var/log/latency-checker.log
exec >> "$LOG" 2>&1

# Install packages
dnf -y install python3 python3-pip cronie amazon-ssm-agent 2>/dev/null || yum -y install python3 python3-pip cronie amazon-ssm-agent 2>/dev/null

# Start services
systemctl enable --now amazon-ssm-agent 2>/dev/null || true
systemctl enable --now crond 2>/dev/null || systemctl enable --now cronie 2>/dev/null || true

# Install Python packages
pip3 install --quiet boto3

# Create script directory
mkdir -p /opt/latency-checker
cd /opt/latency-checker

# Write Python script
cat > latency_checker.py << 'PYTHON_SCRIPT'
import json
import sys
import statistics
import subprocess
import boto3
from datetime import datetime


def ping_host(host: str, count: int = 3, timeout: int = 2):
    """
    Ping a host using the system ping command and return average latency in ms.
    """
    cmd = ["ping", "-c", str(count), "-W", str(timeout), host]
    try:
        proc = subprocess.run(
            cmd,
            capture_output=True,
            text=True,
            check=False,
        )

        if proc.returncode != 0:
            return {
                "host": host,
                "latency_ms": None,
                "status": "error",
                "error": proc.stderr.strip() or proc.stdout.strip() or "ping failed",
            }

        rtt_values = []
        for line in proc.stdout.splitlines():
            if "time=" in line:
                part = line.split("time=")[1]
                ms = part.split()[0]
                try:
                    rtt_values.append(float(ms))
                except ValueError:
                    continue

        if not rtt_values:
            return {
                "host": host,
                "latency_ms": None,
                "status": "parse_error",
                "error": "No RTT samples parsed from ping output",
            }

        return {
            "host": host,
            "latency_ms": round(statistics.mean(rtt_values), 2),
            "status": "success",
            "error": None,
        }
    except Exception as e:
        return {
            "host": host,
            "latency_ms": None,
            "status": "exception",
            "error": str(e),
        }


def main():
    if len(sys.argv) != 4:
        print("Usage: python3 latency_checker.py <region> <bucket_name> <endpoints_json>")
        sys.exit(1)

    region = sys.argv[1]
    bucket_name = sys.argv[2]
    endpoints_json = sys.argv[3]

    try:
        endpoints = json.loads(endpoints_json)
    except json.JSONDecodeError as e:
        print(f"Error parsing endpoints JSON: {e}")
        sys.exit(1)

    # Measure latency for each endpoint (IP or hostname)
    results = []
    for endpoint in endpoints:
        name = endpoint.get("name", "Unknown")
        host = endpoint.get("url", "")  # now treated as host/IP

        if not host:
            continue

        print(f"Checking {name} ({host}) via ICMP ping...")
        result = ping_host(host)
        result["name"] = name
        results.append(result)

    # Create report
    now = datetime.utcnow()
    report = {
        "timestamp": now.isoformat() + "Z",
        "region": region,
        "endpoints": results,
    }

    # Generate S3 key with date partitioning
    year = now.strftime("%Y")
    month = now.strftime("%m")
    day = now.strftime("%d")
    timestamp_str = now.strftime("%Y%m%dT%H%M%S")
    s3_key = f"{region}/{year}/{month}/{day}/{timestamp_str}-{region}.json"

    # Upload to S3
    try:
        s3_client = boto3.client("s3", region_name=region)
        s3_client.put_object(
            Bucket=bucket_name,
            Key=s3_key,
            Body=json.dumps(report, indent=2),
            ContentType="application/json",
        )
        print(f"Report uploaded to s3://{bucket_name}/{s3_key}")
    except Exception as e:
        print(f"Error uploading to S3: {e}")
        sys.exit(1)


if __name__ == "__main__":
    main()
PYTHON_SCRIPT

chmod +x latency_checker.py

# Write gaming endpoints configuration as JSON file
cat > endpoints.json << 'ENDPOINTS_JSON'
${local.endpoints_json}
ENDPOINTS_JSON

# Create wrapper script for cron execution
# This script sets up the environment and calls the Python latency checker
cat > run_latency_check.sh << 'CRON_WRAPPER'
#!/bin/bash
cd /opt/latency-checker
python3 latency_checker.py REGION_PLACEHOLDER BUCKET_PLACEHOLDER "$(cat endpoints.json)"
CRON_WRAPPER

# Replace placeholders with actual region and bucket name
sed -i "s|REGION_PLACEHOLDER|${var.region}|g" run_latency_check.sh
sed -i "s|BUCKET_PLACEHOLDER|${var.data_lake_bucket_name}|g" run_latency_check.sh

chmod +x run_latency_check.sh

# Configure cron job for periodic latency checks
# Removes any existing entry to avoid duplicates, then adds new schedule
(crontab -l 2>/dev/null | grep -v '/opt/latency-checker/run_latency_check.sh' || true; \
 echo "${var.check_interval} /opt/latency-checker/run_latency_check.sh >> /var/log/latency-checker.log 2>&1") | crontab -

# Run initial latency check immediately on instance launch
/opt/latency-checker/run_latency_check.sh

EOF
}

# ----------------------------------------------------------------------------
# EC2 Instance
# ----------------------------------------------------------------------------
# Launches the latency checker instance with:
# - Latest Amazon Linux 2023 AMI
# - Public IP address for internet access
# - IAM instance profile for S3 write permissions
# - User data script for automatic bootstrap
resource "aws_instance" "latency_checker" {
  ami                    = data.aws_ami.amazon_linux.id
  instance_type          = var.instance_type
  subnet_id              = var.subnet_id
  vpc_security_group_ids = [var.security_group_id]
  iam_instance_profile   = aws_iam_instance_profile.ec2_latency_checker.name
  key_name               = var.ssh_key_name

  user_data = local.user_data

  tags = {
    Name = "${var.project_name}-latency-checker-${var.region}-${var.environment}"
  }

  associate_public_ip_address = true
}
