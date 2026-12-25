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
  dev-subnet-backend = {
    subnet-name      = "dev-subnet-backend"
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
  dev-public-ip-backend = {
    pip-name              = "dev-public-ip-backend"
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
    vm-rg                     = "dev-rg"
    vm-size                   = "Standard_B4als_v2"
    vm-admin-username         = "adminuser"
    nsg-name                  = "dev-nsg"
    nsg-rule-name             = "AllowHTTP"
    nsg-rule-priority         = 110
    nsg-rule-port             = "80"
  }
  dev_vm_backend = {
    subnet-name               = "dev-subnet-backend"
    vnet-name                 = "dev-vnet"
    rg-name                   = "dev-rg"
    rg-location               = "Central India"
    pip-name                  = "dev-public-ip-backend"
    nic-name                  = "dev-nic-backend"
    nic-ipconfig-name         = "dev-nic-ipconfig-backend"
    nic-private-ip-allocation = "Dynamic"
    vm-name                   = "dev-vm-backend"
    vm-rg                     = "dev-rg"
    vm-size                   = "Standard_B4als_v2"
    vm-admin-username         = "adminuser"
    nsg-name                  = "dev-nsg-backend"
    nsg-rule-name             = "AllowPort8000"
    nsg-rule-priority         = 120
    nsg-rule-port             = "8000"
  }
}
