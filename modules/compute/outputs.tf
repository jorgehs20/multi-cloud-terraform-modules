# Compute Module - Outputs

output "instance_group_id" {
  description = "ID of the compute scaling group"
  value = coalesce(
    local.is_aws ? try(aws_autoscaling_group.this[0].id, "") : "",
    local.is_gcp ? try(google_compute_region_instance_group_manager.this[0].id, "") : "",
    local.is_azure ? try(azurerm_linux_virtual_machine_scale_set.this[0].id, "") : "",
    ""
  )
}

output "instance_group_name" {
  description = "Name of the compute scaling group"
  value = coalesce(
    local.is_aws ? try(aws_autoscaling_group.this[0].name, "") : "",
    local.is_gcp ? try(google_compute_region_instance_group_manager.this[0].name, "") : "",
    local.is_azure ? try(azurerm_linux_virtual_machine_scale_set.this[0].name, "") : "",
    ""
  )
}

output "resolved_instance_type" {
  description = "The provider-specific instance type used"
  value       = local.resolved_instance_type
}

output "cloud_provider" {
  description = "The cloud provider this module deployed to"
  value       = var.cloud_provider
}

output "scaling_config" {
  description = "Scaling configuration summary"
  value = {
    min_size     = var.min_size
    max_size     = var.max_size
    desired_size = var.desired_size
  }
}
