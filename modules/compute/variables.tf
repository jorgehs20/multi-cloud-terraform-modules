# Compute Module - Variables
# Cloud-agnostic inputs with provider-specific mapping

variable "cloud_provider" {
  description = "Cloud provider to deploy to (aws, gcp, azure)"
  type        = string
  validation {
    condition     = contains(["aws", "gcp", "azure"], var.cloud_provider)
    error_message = "cloud_provider must be one of: aws, gcp, azure"
  }
}

variable "project_name" {
  description = "Name of the project (used for resource naming)"
  type        = string
}

variable "environment" {
  description = "Deployment environment (dev, staging, production)"
  type        = string
  default     = "production"
}

variable "instance_type" {
  description = "Abstract instance size: small, medium, large, xlarge (mapped per provider)"
  type        = string
  default     = "medium"
  validation {
    condition     = contains(["small", "medium", "large", "xlarge"], var.instance_type)
    error_message = "instance_type must be one of: small, medium, large, xlarge"
  }
}

variable "min_size" {
  description = "Minimum number of instances in the scaling group"
  type        = number
  default     = 1
}

variable "max_size" {
  description = "Maximum number of instances in the scaling group"
  type        = number
  default     = 5
}

variable "desired_size" {
  description = "Desired number of instances"
  type        = number
  default     = 2
}

variable "disk_size_gb" {
  description = "Root disk size in GB"
  type        = number
  default     = 50
}

variable "region" {
  description = "Provider region for deployment"
  type        = string
}

variable "subnet_ids" {
  description = "List of subnet IDs for instance placement"
  type        = list(string)
  default     = []
}

variable "security_group_ids" {
  description = "Security group IDs (AWS)"
  type        = list(string)
  default     = []
}

variable "network_id" {
  description = "Network ID (GCP)"
  type        = string
  default     = ""
}

variable "health_check_id" {
  description = "Health check resource ID (GCP)"
  type        = string
  default     = ""
}

variable "resource_group_name" {
  description = "Resource group name (Azure)"
  type        = string
  default     = ""
}

variable "ssh_public_key" {
  description = "SSH public key for instance access (Azure)"
  type        = string
  default     = ""
}
