terraform {
  required_version = ">= 1.9.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = ">= 4.0, < 5.0"
    }
  }
}

provider "azurerm" {
  features {}
}

resource "azurerm_resource_group" "example" {
  name     = "rg-secure-storage-example"
  location = "germanywestcentral"
}

module "storage" {
  source = "../../"

  name                = "stsecureexample001"
  resource_group_name = azurerm_resource_group.example.name
  location            = azurerm_resource_group.example.location
  containers          = ["documents", "backups"]
  tags = {
    environment = "example"
  }
}

output "storage_account_id" {
  value = module.storage.id
}
