variable "vm" {}
data "azurerm_subnet" "subnet" {
  for_each             = var.vm
  name                 = each.value.subnet-name
  virtual_network_name = each.value.vnet-name
  resource_group_name  = each.value.rg-name
}
data "azurerm_public_ip" "public_ip" {
  for_each            = var.vm
  name                = each.value.pip-name
  resource_group_name = each.value.rg-name
}
resource "azurerm_network_interface" "nic" {
  for_each            = var.vm
  name                = each.value.nic-name
  location            = each.value.rg-location
  resource_group_name = each.value.rg-name

  ip_configuration {
    name                          = each.value.nic-ipconfig-name
    subnet_id                     = data.azurerm_subnet.subnet[each.key].id
    private_ip_address_allocation = each.value.nic-private-ip-allocation
    public_ip_address_id          = data.azurerm_public_ip.public_ip[each.key].id
  }
}
resource "azurerm_linux_virtual_machine" "vm" {
  for_each = var.vm

  name                            = each.value.vm-name
  resource_group_name             = each.value.vm-rg
  location                        = each.value.rg-location
  size                            = each.value.vm-size
  admin_username                  = each.value.vm-admin-username
  admin_password                  = each.value.vm-admin-password
  disable_password_authentication = false

  network_interface_ids = [azurerm_network_interface.nic[each.key].id]

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts-gen2"
    version   = "latest"
  }
}
resource "azurerm_network_security_group" "nsg" {
  for_each            = var.vm
  name                = each.value.nsg-name
  location            = each.value.rg-location
  resource_group_name = each.value.rg-name

  security_rule {
    name                       = "AllowSSH"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "22"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }
  security_rule {
    name                       = "AllowHTTP"
    priority                   = 110
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "80"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }
}
resource "azurerm_subnet_network_security_group_association" "nsg_association" {
  for_each                  = var.vm
  subnet_id                 = data.azurerm_subnet.subnet[each.key].id
  network_security_group_id = azurerm_network_security_group.nsg[each.key].id
}
