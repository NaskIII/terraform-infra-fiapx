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

resource "azurerm_storage_account" "storage_account" {
  name                     = "stfiapxvideos"
  resource_group_name      = data.azurerm_resource_group.rg.name
  location                 = "East US 2"
  account_tier             = "Standard"
  account_replication_type = "LRS"
}

resource "azurerm_storage_container" "container_raw" {
  name                  = "videos-raw"
  storage_account_name  = azurerm_storage_account.storage_account.name
  container_access_type = "private"
}

resource "azurerm_storage_container" "container_zip" {
  name                  = "videos-zip"
  storage_account_name  = azurerm_storage_account.storage_account.name
  container_access_type = "private"
}

output "storage_connection_string" {
  value     = azurerm_storage_account.storage_account.primary_connection_string
  sensitive = true
}
