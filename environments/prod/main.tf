module "rg" {
  source = "git::https://github.com/ramanuj19/azure-tf-module-hub.git//modules/azurerm_resource_group?ref=v1.0.0"
  rg     = var.rg
}

module "vnet" {
  source     = "git::https://github.com/ramanuj19/azure-tf-module-hub.git//modules/azurerm_virtual_network?ref=v1.0.0"
  vnet       = var.vnet
  depends_on = [module.rg]
}

module "subnet" {
  source     = "git::https://github.com/ramanuj19/azure-tf-module-hub.git//modules/azurerm_subnet?ref=v1.0.0"
  subnet     = var.subnet
  depends_on = [module.vnet]
}

module "public_ip" {
  source     = "git::https://github.com/ramanuj19/azure-tf-module-hub.git//modules/azurerm_public_ip?ref=v1.0.0"
  public_ip  = var.public_ip
  depends_on = [module.rg]
}

module "vm" {
  source            = "git::https://github.com/ramanuj19/azure-tf-module-hub.git//modules/azurerm_linux_virtual_machine?ref=v1.0.0"
  vm                = var.vm
  vm_admin_password = var.vm_admin_password
  depends_on        = [module.subnet, module.public_ip]
}
