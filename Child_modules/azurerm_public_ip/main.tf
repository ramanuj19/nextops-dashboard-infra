variable "public_ip" {

}
resource "azurerm_public_ip" "public_ip" {
  for_each            = var.public_ip
  name                = each.value.pip-name
  location            = each.value.rg-location
  resource_group_name = each.value.rg-name
  allocation_method   = each.value.pip-allocation-method
}