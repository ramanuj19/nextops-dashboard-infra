module "rg" {
  source = "../../Child_modules/azurerm_resource_group"
  rg     = var.rg
}

module "vnet" {
  source     = "../../Child_modules/azurerm_virtual_network"
  vnet       = var.vnet
  depends_on = [module.rg]
}

module "subnet" {
  source     = "../../Child_modules/azurerm_subnet"
  subnet     = var.subnet
  depends_on = [module.vnet]
}

module "public_ip" {
  source     = "../../Child_modules/azurerm_public_ip"
  public_ip  = var.public_ip
  depends_on = [module.rg]
}

module "vm" {
  source     = "../../Child_modules/azurerm_linux_virtual_machine"
  vm         = var.vm
  depends_on = [module.subnet, module.public_ip]
}

/*
module "postgresql_server" {
  source            = "../../Child_modules/azurerm_postgresql_flexible_server"
  postgresql_server = var.postgresql_server
  depends_on        = [module.rg]
}
*/
