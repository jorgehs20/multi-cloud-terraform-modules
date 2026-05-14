# AWS Kubernetes - EKS Cluster

resource "aws_eks_cluster" "this" {
  count    = local.is_aws ? 1 : 0
  name     = "${var.project_name}-${var.environment}"
  role_arn = var.cluster_role_arn
  version  = var.cluster_version

  vpc_config {
    subnet_ids              = var.subnet_ids
    endpoint_private_access = true
    endpoint_public_access  = var.enable_public_access
    security_group_ids      = var.security_group_ids
  }

  encryption_config {
    provider {
      key_arn = var.kms_key_arn
    }
    resources = ["secrets"]
  }

  enabled_cluster_log_types = ["api", "audit", "authenticator", "controllerManager", "scheduler"]

  tags = merge(local.common_tags, {
    Name = "${var.project_name}-${var.environment}-eks"
  })
}

resource "aws_eks_node_group" "this" {
  count           = local.is_aws ? 1 : 0
  cluster_name    = aws_eks_cluster.this[0].name
  node_group_name = "${var.project_name}-${var.environment}-nodes"
  node_role_arn   = var.node_role_arn
  subnet_ids      = var.subnet_ids
  instance_types  = [local.resolved_node_type]

  scaling_config {
    desired_size = var.node_count
    max_size     = var.node_max_count
    min_size     = var.node_min_count
  }

  update_config {
    max_unavailable = 1
  }

  labels = {
    environment = var.environment
    project     = var.project_name
  }

  tags = merge(local.common_tags, {
    Name = "${var.project_name}-${var.environment}-node-group"
  })

  lifecycle {
    ignore_changes = [scaling_config[0].desired_size]
  }
}

resource "aws_eks_addon" "vpc_cni" {
  count        = local.is_aws ? 1 : 0
  cluster_name = aws_eks_cluster.this[0].name
  addon_name   = "vpc-cni"
}

resource "aws_eks_addon" "coredns" {
  count        = local.is_aws ? 1 : 0
  cluster_name = aws_eks_cluster.this[0].name
  addon_name   = "coredns"
}
