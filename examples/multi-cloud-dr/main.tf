# Multi-Cloud Disaster Recovery Example
# Active (AWS) + Passive (GCP) configuration

terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    google = {
      source  = "hashicorp/google"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

provider "google" {
  project = var.gcp_project_id
  region  = var.gcp_region
}

variable "project_name" {
  default = "myapp-dr"
}

variable "environment" {
  default = "production"
}

variable "aws_region" {
  default = "eu-west-1"
}

variable "gcp_region" {
  default = "europe-west1"
}

variable "gcp_project_id" {
  description = "GCP Project ID"
  type        = string
}

# ============================================
# PRIMARY SITE: AWS (Active)
# ============================================

module "aws_network" {
  source         = "../../modules/networking"
  cloud_provider = "aws"
  project_name   = "${var.project_name}-primary"
  environment    = var.environment
  region         = var.aws_region
  vpc_cidr       = "10.0.0.0/16"
  subnet_count   = 3

  availability_zones     = ["${var.aws_region}a", "${var.aws_region}b", "${var.aws_region}c"]
  enable_internet_access = true
}

module "aws_kubernetes" {
  source         = "../../modules/kubernetes"
  cloud_provider = "aws"
  project_name   = "${var.project_name}-primary"
  environment    = var.environment
  region         = var.aws_region

  cluster_version = "1.28"
  node_count      = 3
  node_min_count  = 3
  node_max_count  = 15
  node_size       = "large"
  subnet_ids      = module.aws_network.subnet_ids
}

# ============================================
# DR SITE: GCP (Passive / Warm Standby)
# ============================================

module "gcp_network" {
  source         = "../../modules/networking"
  cloud_provider = "gcp"
  project_name   = "${var.project_name}-dr"
  environment    = var.environment
  region         = var.gcp_region
  vpc_cidr       = "10.1.0.0/16"
  subnet_count   = 2

  enable_internet_access = true
}

module "gcp_kubernetes" {
  source         = "../../modules/kubernetes"
  cloud_provider = "gcp"
  project_name   = "${var.project_name}-dr"
  environment    = var.environment
  region         = var.gcp_region

  cluster_version = "1.28"
  node_count      = 1  # Minimal standby
  node_min_count  = 1
  node_max_count  = 15  # Can scale up on failover
  node_size       = "medium"
  subnet_ids      = module.gcp_network.subnet_ids
  network_id      = module.gcp_network.network_id
  gcp_project_id  = var.gcp_project_id
}

# ============================================
# Outputs
# ============================================

output "primary_cluster" {
  value = {
    provider = "aws"
    name     = module.aws_kubernetes.cluster_name
    endpoint = module.aws_kubernetes.cluster_endpoint
    role     = "active"
  }
}

output "dr_cluster" {
  value = {
    provider = "gcp"
    name     = module.gcp_kubernetes.cluster_name
    endpoint = module.gcp_kubernetes.cluster_endpoint
    role     = "passive-standby"
  }
}

output "failover_instructions" {
  value = <<-EOT
    To failover to GCP DR site:
    1. Scale GCP node pool: set node_count = 3, node_min_count = 3
    2. Update DNS to point to GCP cluster endpoint
    3. Verify workloads are running on GCP
    4. Monitor AWS site for recovery
  EOT
}
