#!/usr/bin/env python3
"""
Latency checker script - pings gaming endpoints and uploads results to S3
Usage: python3 latency_checker.py <region> <bucket_name> <endpoints_json>
"""

import json
import sys
import statistics
import subprocess
import boto3
from datetime import datetime


def ping_host(host: str, count: int = 3, timeout: int = 2):
    """Ping a host and return average latency in ms"""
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

    results = []
    for endpoint in endpoints:
        name = endpoint.get("name", "Unknown")
        host = endpoint.get("url", "")

        if not host:
            continue

        print(f"Checking {name} ({host})...")
        result = ping_host(host)
        result["name"] = name
        results.append(result)

    now = datetime.utcnow()
    report = {
        "timestamp": now.isoformat() + "Z",
        "region": region,
        "endpoints": results
    }

    year = now.strftime("%Y")
    month = now.strftime("%m")
    day = now.strftime("%d")
    timestamp_str = now.strftime("%Y%m%dT%H%M%S")
    s3_key = f"{region}/{year}/{month}/{day}/{timestamp_str}-{region}.json"

    try:
        s3_client = boto3.client('s3', region_name=region)
        s3_client.put_object(
            Bucket=bucket_name,
            Key=s3_key,
            Body=json.dumps(report, indent=2),
            ContentType='application/json'
        )
        print(f"Report uploaded to s3://{bucket_name}/{s3_key}")
    except Exception as e:
        print(f"Error uploading to S3: {e}")
        sys.exit(1)


if __name__ == "__main__":
    main()
