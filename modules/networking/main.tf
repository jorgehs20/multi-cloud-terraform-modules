# Multi-Cloud Networking Module - Main Router

terraform {
  required_version = ">= 1.5.0"
}

locals {
  is_aws   = var.cloud_provider == "aws"
  is_gcp   = var.cloud_provider == "gcp"
  is_azure = var.cloud_provider == "azure"

  # Calculate subnet CIDRs from VPC CIDR
  subnet_newbits = var.subnet_newbits
  subnet_cidrs = [
    for i in range(var.subnet_count) :
    cidrsubnet(var.vpc_cidr, local.subnet_newbits, i)
  ]

  common_tags = {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "terraform"
    Module      = "networking"
  }
}
