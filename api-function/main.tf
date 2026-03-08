terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.0"
    }
  }
}

provider "azurerm" {
  features {}
}

variable "fiapx_app_settings" {
  type = map(string)
  default = {
    "FUNCTIONS_WORKER_RUNTIME"                           = "dotnet-isolated"
    "FUNCTIONS_EXTENSION_VERSION"                        = "~4"
    "AZURE_FUNCTIONS_ENVIRONMENT"                        = "Production"
    "APPLICATIONINSIGHTS_CONNECTION_STRING"              = "..."

    "FiapX__ServiceBus__Connection"                      = "..."
    "FiapXServiceBusConnection"                          = "..."
    "FiapX__ServiceBus__QueueName"                       = "video-processing-queue"
    "FiapXServiceBusQueueName"                           = "video-processing-queue"

    "FiapX__Cosmos__ConnectionString"                    = "..."
    "FiapX__Cosmos__DatabaseName"                        = "FiapXDb"
    "FiapX__Cosmos__ContainerName"                       = "Videos"

    "FiapX__Storage__ConnectionString"                   = "..."
    "FiapX__Storage__ContainerRaw"                       = "videos-raw"
    "FiapX__Storage__ContainerZip"                       = "videos-zip"

    "FiapX__JwtSecret"                                   = "MinhaChaveSuperSecretaDoTechChallengeFiapX2026!"

    "FiapX__AzureCommunicationServices__SenderAddress"   = "..."
    "FiapX__AzureCommunicationServices__ConnectionString" = "..."
  }
}

data "azurerm_resource_group" "rg" {
  name = "rg-fiapx"
}

resource "azurerm_service_plan" "app_plan2" {
  name                = "asp-fiapx-functions"
  resource_group_name = data.azurerm_resource_group.rg.name
  location            = "eastus2"
  os_type             = "Linux"
  sku_name            = "Y1"
}

# --- API ---
resource "azurerm_storage_account" "st_api2" {
  name                     = "stfiapxapi2"
  resource_group_name      = data.azurerm_resource_group.rg.name
  location                 = "eastus2"
  account_tier             = "Standard"
  account_replication_type = "LRS"
}

resource "azurerm_linux_function_app" "func_api2" {
  name                       = "func-fiapx-api2"
  resource_group_name        = data.azurerm_resource_group.rg.name
  location                   = "eastus2"
  storage_account_name       = azurerm_storage_account.st_api2.name
  storage_account_access_key = azurerm_storage_account.st_api2.primary_access_key
  service_plan_id            = azurerm_service_plan.app_plan2.id

  site_config {
    application_stack {
      dotnet_version              = "8.0"
      use_dotnet_isolated_runtime = true
    }
  }

  app_settings = merge(var.fiapx_app_settings, {
    "AzureWebJobsStorage"     = azurerm_storage_account.st_api2.primary_connection_string
    "FiapX__SystemUrl"        = "https://func-fiapx-api2.azurewebsites.net"
    "WEBSITE_RUN_FROM_PACKAGE" = "1"
  })
}

# --- WORKER ---
resource "azurerm_storage_account" "st_worker2" {
  name                     = "stfiapxworker2"
  resource_group_name      = data.azurerm_resource_group.rg.name
  location                 = "eastus2"
  account_tier             = "Standard"
  account_replication_type = "LRS"
}

resource "azurerm_linux_function_app" "func_worker2" {
  name                       = "func-fiapx-worker2"
  resource_group_name        = data.azurerm_resource_group.rg.name
  location                   = "eastus2"
  storage_account_name       = azurerm_storage_account.st_worker2.name
  storage_account_access_key = azurerm_storage_account.st_worker2.primary_access_key
  service_plan_id            = azurerm_service_plan.app_plan2.id

  site_config {
    application_stack {
      dotnet_version              = "8.0"
      use_dotnet_isolated_runtime = true
    }
  }

  app_settings = merge(var.fiapx_app_settings, {
    "AzureWebJobsStorage"      = azurerm_storage_account.st_worker2.primary_connection_string
    "WEBSITE_RUN_FROM_PACKAGE" = "1"
  })
}
