# Networking Module - Outputs

output "network_id" {
  description = "ID of the created network (VPC/VNet)"
  value = coalesce(
    local.is_aws ? try(aws_vpc.this[0].id, "") : "",
    local.is_gcp ? try(google_compute_network.this[0].id, "") : "",
    local.is_azure ? try(azurerm_virtual_network.this[0].id, "") : "",
    ""
  )
}

output "subnet_ids" {
  description = "List of subnet IDs"
  value = coalesce(
    local.is_aws ? [for s in aws_subnet.public : s.id] : null,
    local.is_gcp ? [for s in google_compute_subnetwork.this : s.id] : null,
    local.is_azure ? [for s in azurerm_subnet.this : s.id] : null,
    []
  )
}

output "subnet_cidrs" {
  description = "CIDR blocks of created subnets"
  value       = local.subnet_cidrs
}

output "network_cidr" {
  description = "The VPC/VNet CIDR block"
  value       = var.vpc_cidr
}

output "security_group_id" {
  description = "Default security group / NSG ID"
  value = coalesce(
    local.is_azure ? try(azurerm_network_security_group.this[0].id, "") : "",
    ""
  )
}

output "cloud_provider" {
  description = "The cloud provider deployed to"
  value       = var.cloud_provider
}
