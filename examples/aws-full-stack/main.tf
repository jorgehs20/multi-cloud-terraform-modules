# Full AWS Stack Example
# Deploys networking, compute, and Kubernetes on AWS

terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.region
}

variable "region" {
  default = "eu-west-1"
}

variable "project_name" {
  default = "myapp"
}

variable "environment" {
  default = "production"
}

# Networking
module "network" {
  source         = "../../modules/networking"
  cloud_provider = "aws"
  project_name   = var.project_name
  environment    = var.environment
  region         = var.region
  vpc_cidr       = "10.0.0.0/16"
  subnet_count   = 3

  availability_zones     = ["${var.region}a", "${var.region}b", "${var.region}c"]
  enable_internet_access = true
}

# Compute (Auto Scaling Group)
module "compute" {
  source         = "../../modules/compute"
  cloud_provider = "aws"
  project_name   = var.project_name
  environment    = var.environment
  region         = var.region
  instance_type  = "medium"
  min_size       = 2
  max_size       = 8
  desired_size   = 3
  subnet_ids     = module.network.subnet_ids
}

# Kubernetes (EKS)
module "kubernetes" {
  source         = "../../modules/kubernetes"
  cloud_provider = "aws"
  project_name   = var.project_name
  environment    = var.environment
  region         = var.region

  cluster_version  = "1.28"
  node_count       = 3
  node_min_count   = 2
  node_max_count   = 10
  node_size        = "medium"
  subnet_ids       = module.network.subnet_ids
  cluster_role_arn = aws_iam_role.eks_cluster.arn
  node_role_arn    = aws_iam_role.eks_nodes.arn
}

# IAM Roles for EKS
resource "aws_iam_role" "eks_cluster" {
  name = "${var.project_name}-${var.environment}-eks-cluster"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = { Service = "eks.amazonaws.com" }
    }]
  })
}

resource "aws_iam_role_policy_attachment" "eks_cluster" {
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSClusterPolicy"
  role       = aws_iam_role.eks_cluster.name
}

resource "aws_iam_role" "eks_nodes" {
  name = "${var.project_name}-${var.environment}-eks-nodes"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = { Service = "ec2.amazonaws.com" }
    }]
  })
}

resource "aws_iam_role_policy_attachment" "eks_worker" {
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSWorkerNodePolicy"
  role       = aws_iam_role.eks_nodes.name
}

# Outputs
output "vpc_id" {
  value = module.network.network_id
}

output "eks_cluster_name" {
  value = module.kubernetes.cluster_name
}

output "eks_endpoint" {
  value = module.kubernetes.cluster_endpoint
}
