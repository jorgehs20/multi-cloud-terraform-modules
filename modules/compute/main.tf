# Multi-Cloud Compute Module - Main Router
# Routes to provider-specific implementation based on var.cloud_provider

terraform {
  required_version = ">= 1.5.0"
}

locals {
  is_aws   = var.cloud_provider == "aws"
  is_gcp   = var.cloud_provider == "gcp"
  is_azure = var.cloud_provider == "azure"

  # Instance type mapping: abstract size → provider-specific type
  instance_type_map = {
    small = {
      aws   = "t3.small"
      gcp   = "e2-small"
      azure = "Standard_B1ms"
    }
    medium = {
      aws   = "t3.medium"
      gcp   = "e2-medium"
      azure = "Standard_B2s"
    }
    large = {
      aws   = "m5.large"
      gcp   = "e2-standard-2"
      azure = "Standard_D2s_v3"
    }
    xlarge = {
      aws   = "m5.xlarge"
      gcp   = "e2-standard-4"
      azure = "Standard_D4s_v3"
    }
  }

  resolved_instance_type = local.instance_type_map[var.instance_type][var.cloud_provider]

  common_tags = {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "terraform"
    Module      = "compute"
  }
}
