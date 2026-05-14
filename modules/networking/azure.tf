# Azure Networking - VNet, Subnets, NSGs

resource "azurerm_virtual_network" "this" {
  count               = local.is_azure ? 1 : 0
  name                = "${var.project_name}-${var.environment}-vnet"
  address_space       = [var.vpc_cidr]
  location            = var.region
  resource_group_name = var.resource_group_name

  tags = local.common_tags
}

resource "azurerm_subnet" "this" {
  count                = local.is_azure ? var.subnet_count : 0
  name                 = "${var.project_name}-${var.environment}-subnet-${count.index}"
  resource_group_name  = var.resource_group_name
  virtual_network_name = azurerm_virtual_network.this[0].name
  address_prefixes     = [local.subnet_cidrs[count.index]]
}

resource "azurerm_network_security_group" "this" {
  count               = local.is_azure ? 1 : 0
  name                = "${var.project_name}-${var.environment}-nsg"
  location            = var.region
  resource_group_name = var.resource_group_name

  security_rule {
    name                       = "AllowVNetInbound"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "VirtualNetwork"
    destination_address_prefix = "VirtualNetwork"
  }

  security_rule {
    name                       = "DenyAllInbound"
    priority                   = 4096
    direction                  = "Inbound"
    access                     = "Deny"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }

  tags = local.common_tags
}

resource "azurerm_subnet_network_security_group_association" "this" {
  count                     = local.is_azure ? var.subnet_count : 0
  subnet_id                 = azurerm_subnet.this[count.index].id
  network_security_group_id = azurerm_network_security_group.this[0].id
}

resource "azurerm_network_watcher_flow_log" "this" {
  count                = local.is_azure && var.enable_flow_logs ? 1 : 0
  name                 = "${var.project_name}-${var.environment}-flow-log"
  network_watcher_name = var.network_watcher_name
  resource_group_name  = var.resource_group_name

  network_security_group_id = azurerm_network_security_group.this[0].id
  storage_account_id        = var.flow_log_storage_account_id
  enabled                   = true

  retention_policy {
    enabled = true
    days    = 30
  }
}
