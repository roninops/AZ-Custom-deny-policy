terraform {
  backend "azurerm" {
    subscription_id      = "f2a7dfca-4224-42db-a53d-3a008b18164a"
    resource_group_name  = "CIMT-P-terraform-state-rg"
    storage_account_name = "cimtpweterraformstatestg"
    container_name       = "solution-sp-statefile"
    key                  = "CLOUD-EXAMPLE-SOLUTION-solution-sp.tfstate" # replace CLOUD-EXAMPLE-SOLUTION with your solution_id to match: "<solution_id>-solution-sp.tfstate"
  }
}
