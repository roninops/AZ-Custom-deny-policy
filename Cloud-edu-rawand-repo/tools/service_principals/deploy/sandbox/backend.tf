terraform {
  backend "azurerm" {
    subscription_id      = "64c7e3de-eb49-4deb-9952-979724c9dba2"
    resource_group_name  = "tf-state-backend-rg"
    storage_account_name = "tfbackendcimtsandboxstg"
    container_name       = "deploy-sp-statefile"
    key                  = "Cloud-edu-rawand-repo-sb-deploy-sp.tfstate" # replace CLOUD-EXAMPLE-SOLUTION with your solution_id to match: "<solution_id>-sb-deploy-sp.tfstate"
  }
}
