# Kubernetes Module - Variables

variable "cloud_provider" {
  description = "Cloud provider to deploy to (aws, gcp, azure)"
  type        = string
  validation {
    condition     = contains(["aws", "gcp", "azure"], var.cloud_provider)
    error_message = "cloud_provider must be one of: aws, gcp, azure"
  }
}

variable "project_name" {
  description = "Name of the project"
  type        = string
}

variable "environment" {
  description = "Deployment environment"
  type        = string
  default     = "production"
}

variable "cluster_version" {
  description = "Kubernetes version"
  type        = string
  default     = "1.28"
}

variable "region" {
  description = "Provider region"
  type        = string
}

variable "node_count" {
  description = "Desired number of worker nodes"
  type        = number
  default     = 3
}

variable "node_min_count" {
  description = "Minimum number of worker nodes (autoscaling)"
  type        = number
  default     = 1
}

variable "node_max_count" {
  description = "Maximum number of worker nodes (autoscaling)"
  type        = number
  default     = 10
}

variable "node_size" {
  description = "Abstract node size: small, medium, large"
  type        = string
  default     = "medium"
}

variable "node_disk_size_gb" {
  description = "Disk size for worker nodes in GB"
  type        = number
  default     = 100
}

variable "subnet_ids" {
  description = "Subnet IDs for the cluster"
  type        = list(string)
}

variable "network_id" {
  description = "Network ID (GCP)"
  type        = string
  default     = ""
}

variable "enable_public_access" {
  description = "Enable public API endpoint"
  type        = bool
  default     = false
}

variable "security_group_ids" {
  description = "Security group IDs (AWS)"
  type        = list(string)
  default     = []
}

variable "cluster_role_arn" {
  description = "IAM role ARN for EKS cluster (AWS)"
  type        = string
  default     = ""
}

variable "node_role_arn" {
  description = "IAM role ARN for EKS nodes (AWS)"
  type        = string
  default     = ""
}

variable "kms_key_arn" {
  description = "KMS key ARN for encryption (AWS)"
  type        = string
  default     = ""
}

variable "gcp_project_id" {
  description = "GCP project ID"
  type        = string
  default     = ""
}

variable "resource_group_name" {
  description = "Resource group name (Azure)"
  type        = string
  default     = ""
}

variable "log_analytics_workspace_id" {
  description = "Log Analytics workspace ID (Azure)"
  type        = string
  default     = ""
}

variable "enable_additional_node_pool" {
  description = "Create an additional node pool (Azure)"
  type        = bool
  default     = false
}
