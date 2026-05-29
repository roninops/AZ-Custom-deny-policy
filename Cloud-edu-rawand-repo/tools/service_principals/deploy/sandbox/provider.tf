terraform {
  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~>4.0"
    }
    azuread = {
      source  = "hashicorp/azuread"
      version = "~>3.0"
    }
  }
}

provider "azurerm" {
  features {}
  subscription_id = "64c7e3de-eb49-4deb-9952-979724c9dba2"
  tenant_id       = "421c9c18-32c7-4250-84e0-c1626f963b1f"
}
