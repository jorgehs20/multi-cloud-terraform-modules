# Multi-Cloud Kubernetes Module - Main Router

terraform {
  required_version = ">= 1.5.0"
}

locals {
  is_aws   = var.cloud_provider == "aws"
  is_gcp   = var.cloud_provider == "gcp"
  is_azure = var.cloud_provider == "azure"

  # Node instance type mapping
  node_type_map = {
    small = {
      aws   = "t3.medium"
      gcp   = "e2-medium"
      azure = "Standard_B2s"
    }
    medium = {
      aws   = "m5.large"
      gcp   = "e2-standard-2"
      azure = "Standard_D2s_v3"
    }
    large = {
      aws   = "m5.xlarge"
      gcp   = "e2-standard-4"
      azure = "Standard_D4s_v3"
    }
  }

  resolved_node_type = local.node_type_map[var.node_size][var.cloud_provider]

  common_tags = {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "terraform"
    Module      = "kubernetes"
  }
}
