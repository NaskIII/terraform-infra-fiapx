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

resource "azurerm_resource_group" "rg" {
  name     = "rg-fiapx"
  location = "East US"
}

resource "azurerm_email_communication_service" "email_service" {
  name                = "email-fiapx"
  resource_group_name = azurerm_resource_group.rg.name
  data_location       = "United States"
}

resource "azurerm_email_communication_service_domain" "managed_domain" {
  name              = "AzureManagedDomain"
  email_service_id  = azurerm_email_communication_service.email_service.id
  domain_management = "AzureManaged"
}

resource "azurerm_communication_service" "acs" {
  name                = "acs-fiapx"
  resource_group_name = azurerm_resource_group.rg.name
  data_location       = "United States"
}

output "acs_connection_string" {
  value     = azurerm_communication_service.acs.primary_connection_string
  sensitive = true
}

output "sender_domain" {
  value = azurerm_email_communication_service_domain.managed_domain.from_sender_domain
}
