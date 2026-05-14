# Networking Module - Variables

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

variable "vpc_cidr" {
  description = "CIDR block for the VPC/VNet"
  type        = string
  default     = "10.0.0.0/16"
}

variable "region" {
  description = "Provider region"
  type        = string
}

variable "subnet_count" {
  description = "Number of subnets to create"
  type        = number
  default     = 3
}

variable "subnet_newbits" {
  description = "Additional bits for subnet CIDR calculation"
  type        = number
  default     = 8
}

variable "availability_zones" {
  description = "List of availability zones (AWS)"
  type        = list(string)
  default     = []
}

variable "enable_internet_access" {
  description = "Enable internet gateway/NAT"
  type        = bool
  default     = true
}

variable "enable_flow_logs" {
  description = "Enable VPC/VNet flow logs"
  type        = bool
  default     = false
}

variable "resource_group_name" {
  description = "Resource group name (Azure)"
  type        = string
  default     = ""
}

variable "flow_log_role_arn" {
  description = "IAM role ARN for flow logs (AWS)"
  type        = string
  default     = ""
}

variable "flow_log_destination" {
  description = "Flow log destination ARN (AWS)"
  type        = string
  default     = ""
}

variable "network_watcher_name" {
  description = "Network Watcher name (Azure)"
  type        = string
  default     = ""
}

variable "flow_log_storage_account_id" {
  description = "Storage account for flow logs (Azure)"
  type        = string
  default     = ""
}
