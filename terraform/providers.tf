terraform {
  required_version = ">= 1.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

# Default provider for us-east-1
provider "aws" {
  region = var.regions["us_east"]

  default_tags {
    tags = {
      Project     = var.project_name
      ManagedBy   = "Terraform"
      Environment = var.environment
    }
  }
}

# Provider alias for eu-west-1
provider "aws" {
  alias  = "eu_west"
  region = var.regions["eu_west"]

  default_tags {
    tags = {
      Project     = var.project_name
      ManagedBy   = "Terraform"
      Environment = var.environment
    }
  }
}

# Provider alias for ap-southeast-1
provider "aws" {
  alias  = "ap_southeast"
  region = var.regions["ap_southeast"]

  default_tags {
    tags = {
      Project     = var.project_name
      ManagedBy   = "Terraform"
      Environment = var.environment
    }
  }
}
