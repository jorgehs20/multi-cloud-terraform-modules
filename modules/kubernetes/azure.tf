# Azure Kubernetes - AKS Cluster

resource "azurerm_kubernetes_cluster" "this" {
  count               = local.is_azure ? 1 : 0
  name                = "${var.project_name}-${var.environment}-aks"
  location            = var.region
  resource_group_name = var.resource_group_name
  dns_prefix          = "${var.project_name}-${var.environment}"
  kubernetes_version  = var.cluster_version

  default_node_pool {
    name                = "default"
    node_count          = var.node_count
    vm_size             = local.resolved_node_type
    os_disk_size_gb     = var.node_disk_size_gb
    vnet_subnet_id      = var.subnet_ids[0]
    min_count           = var.node_min_count
    max_count           = var.node_max_count
    enable_auto_scaling = true
    max_pods            = 110

    tags = local.common_tags
  }

  identity {
    type = "SystemAssigned"
  }

  network_profile {
    network_plugin    = "azure"
    network_policy    = "calico"
    load_balancer_sku = "standard"
    service_cidr      = "10.100.0.0/16"
    dns_service_ip    = "10.100.0.10"
  }

  oms_agent {
    log_analytics_workspace_id = var.log_analytics_workspace_id
  }

  azure_active_directory_role_based_access_control {
    managed                = true
    azure_rbac_enabled     = true
  }

  auto_scaler_profile {
    balance_similar_node_groups = true
    scale_down_delay_after_add  = "10m"
    scale_down_unneeded         = "10m"
  }

  tags = merge(local.common_tags, {
    Name = "${var.project_name}-${var.environment}-aks"
  })
}

resource "azurerm_kubernetes_cluster_node_pool" "additional" {
  count                 = local.is_azure && var.enable_additional_node_pool ? 1 : 0
  name                  = "workload"
  kubernetes_cluster_id = azurerm_kubernetes_cluster.this[0].id
  vm_size               = local.resolved_node_type
  node_count            = var.node_count
  min_count             = var.node_min_count
  max_count             = var.node_max_count
  enable_auto_scaling   = true
  os_disk_size_gb       = var.node_disk_size_gb
  vnet_subnet_id        = length(var.subnet_ids) > 1 ? var.subnet_ids[1] : var.subnet_ids[0]

  node_labels = {
    "workload" = "application"
  }

  tags = local.common_tags
}
