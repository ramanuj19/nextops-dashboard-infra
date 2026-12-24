rg = {
  dev-rg = {
    rg-name     = "dev-rg"
    rg-location = "Central India"
  }
}

vnet = {
  dev-vnet = {
    vnet-name     = "dev-vnet"
    address_space = ["10.0.0.0/16"]
    rg-location   = "Central India"
    rg-name       = "dev-rg"
  }
}

subnet = {
  dev-subnet = {
    subnet-name      = "dev-subnet"
    address_prefixes = ["10.0.1.0/24"]
    vnet-name        = "dev-vnet"
    rg-name          = "dev-rg"
  }
  dev-subnet01 = {
    subnet-name      = "dev-subnet-q"
    address_prefixes = ["10.0.2.0/24"]
    vnet-name        = "dev-vnet"
    rg-name          = "dev-rg"
  }
}

public_ip = {
  dev-public-ip = {
    pip-name              = "dev-public-ip"
    rg-location           = "Central India"
    rg-name               = "dev-rg"
    pip-allocation-method = "Static"
  }
  dev-public-ip01 = {
    pip-name              = "dev-public-ip-q"
    rg-location           = "Central India"
    rg-name               = "dev-rg"
    pip-allocation-method = "Static"
  }
}


vm = {
  dev_vm = {
    subnet-name               = "dev-subnet"
    vnet-name                 = "dev-vnet"
    rg-name                   = "dev-rg"
    rg-location               = "Central India"
    pip-name                  = "dev-public-ip"
    nic-name                  = "dev-nic"
    nic-ipconfig-name         = "dev-nic-ipconfig"
    nic-private-ip-allocation = "Dynamic"
    vm-name                   = "dev-vm"
    vm-location               = "Central India"
    vm-rg                     = "dev-rg"
    vm-nic                    = "dev-nic"
    vm-size                   = "Standard_B4als_v2"
    vm-os-disk-name           = "dev_os_disk"
    vm-os-disk-caching        = "ReadWrite"
    vm-os-disk-storage-type   = "Standard_LRS"
    vm-admin-username         = "adminuser"
    vm-admin-password         = "P@ssw0rd123!"
    nsg-name                  = "dev-nsg"
  }
  dev_vm_Query = {
    subnet-name               = "dev-subnet-q"
    vnet-name                 = "dev-vnet"
    rg-name                   = "dev-rg"
    rg-location               = "Central India"
    pip-name                  = "dev-public-ip-q"
    nic-name                  = "dev-nic-q"
    nic-ipconfig-name         = "dev-nic-ip-qonfig-q"
    nic-private-ip-allocation = "Dynamic"
    vm-name                   = "dev-vm-q"
    vm-location               = "Central India"
    vm-rg                     = "dev-rg"
    vm-nic                    = "dev-nic-q"
    vm-size                   = "Standard_B4als_v2"
    vm-os-disk-name           = "dev_os_disk"
    vm-os-disk-caching        = "ReadWrite"
    vm-os-disk-storage-type   = "Standard_LRS"
    vm-admin-username         = "adminuser"
    vm-admin-password         = "P@ssw0rd123!"
    nsg-name                  = "dev-nsg"
  }
}
