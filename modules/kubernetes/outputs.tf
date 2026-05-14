# Kubernetes Module - Outputs

output "cluster_id" {
  description = "ID of the Kubernetes cluster"
  value = coalesce(
    local.is_aws ? try(aws_eks_cluster.this[0].id, "") : "",
    local.is_gcp ? try(google_container_cluster.this[0].id, "") : "",
    local.is_azure ? try(azurerm_kubernetes_cluster.this[0].id, "") : "",
    ""
  )
}

output "cluster_name" {
  description = "Name of the Kubernetes cluster"
  value = coalesce(
    local.is_aws ? try(aws_eks_cluster.this[0].name, "") : "",
    local.is_gcp ? try(google_container_cluster.this[0].name, "") : "",
    local.is_azure ? try(azurerm_kubernetes_cluster.this[0].name, "") : "",
    ""
  )
}

output "cluster_endpoint" {
  description = "Kubernetes API endpoint"
  value = coalesce(
    local.is_aws ? try(aws_eks_cluster.this[0].endpoint, "") : "",
    local.is_gcp ? try(google_container_cluster.this[0].endpoint, "") : "",
    local.is_azure ? try(azurerm_kubernetes_cluster.this[0].fqdn, "") : "",
    ""
  )
}

output "cluster_version" {
  description = "Running Kubernetes version"
  value       = var.cluster_version
}

output "node_instance_type" {
  description = "Resolved node instance type"
  value       = local.resolved_node_type
}

output "cloud_provider" {
  description = "The cloud provider deployed to"
  value       = var.cloud_provider
}
