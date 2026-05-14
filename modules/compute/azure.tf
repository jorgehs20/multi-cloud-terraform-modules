# Azure Compute - Virtual Machine Scale Set

resource "azurerm_linux_virtual_machine_scale_set" "this" {
  count               = local.is_azure ? 1 : 0
  name                = "${var.project_name}-${var.environment}-vmss"
  resource_group_name = var.resource_group_name
  location            = var.region
  sku                 = local.resolved_instance_type
  instances           = var.desired_size

  admin_username = "adminuser"

  admin_ssh_key {
    username   = "adminuser"
    public_key = var.ssh_public_key
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts-gen2"
    version   = "latest"
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Premium_LRS"
    disk_size_gb         = var.disk_size_gb
  }

  network_interface {
    name    = "${var.project_name}-nic"
    primary = true

    ip_configuration {
      name      = "internal"
      primary   = true
      subnet_id = var.subnet_ids[0]
    }
  }

  automatic_instance_repair {
    enabled      = true
    grace_period = "PT30M"
  }

  tags = merge(local.common_tags, {
    Name = "${var.project_name}-${var.environment}-vmss"
  })
}

resource "azurerm_monitor_autoscale_setting" "this" {
  count               = local.is_azure ? 1 : 0
  name                = "${var.project_name}-${var.environment}-autoscale"
  resource_group_name = var.resource_group_name
  location            = var.region
  target_resource_id  = azurerm_linux_virtual_machine_scale_set.this[0].id

  profile {
    name = "default"

    capacity {
      default = var.desired_size
      minimum = var.min_size
      maximum = var.max_size
    }

    rule {
      metric_trigger {
        metric_name        = "Percentage CPU"
        metric_resource_id = azurerm_linux_virtual_machine_scale_set.this[0].id
        time_grain         = "PT1M"
        statistic          = "Average"
        time_window        = "PT5M"
        time_aggregation   = "Average"
        operator           = "GreaterThan"
        threshold          = 70
      }

      scale_action {
        direction = "Increase"
        type      = "ChangeCount"
        value     = "2"
        cooldown  = "PT5M"
      }
    }
  }
}
