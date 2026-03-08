terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.80"
    }
  }
}

provider "azurerm" {
  features {}
}

data "azurerm_resource_group" "rg" {
  name = "rg-fiapx"
}

resource "azurerm_servicebus_namespace" "sb_namespace" {
  name                = "fiapx-servicebus-namespace"
  location            = "East US 2"
  resource_group_name = data.azurerm_resource_group.rg.name
  sku                 = "Standard"
}

resource "azurerm_servicebus_queue" "video_queue" {
  name                                    = "video-processing-queue"
  namespace_id                            = azurerm_servicebus_namespace.sb_namespace.id
  dead_lettering_on_message_expiration    = false
  default_message_ttl                     = "PT1H"
  duplicate_detection_history_time_window = "PT20S"
  lock_duration                           = "PT1M"
  max_delivery_count                      = 10
  requires_duplicate_detection            = false
  requires_session                        = false
}

output "servicebus_connection_string" {
  value     = azurerm_servicebus_namespace.sb_namespace.default_primary_connection_string
  sensitive = true
}
