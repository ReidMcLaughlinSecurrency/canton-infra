terraform {
  backend "azurerm" {
    resource_group_name  = "ctsapp_tfstate_rg"
    storage_account_name = "ctsapptfsaddatfstate"
    container_name       = "ctsapptfscddatfstate"
    key                  = "ctsapp2/dev/ctsapp2-infra-azure/terraform.tfstate"
  }
}
