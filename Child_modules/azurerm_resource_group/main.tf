variable "rg" {}

resource "azurerm_resource_group" "rg" {
    for_each = var.rg
  name     = each.value.rg-name
  location = each.value.rg-location
}