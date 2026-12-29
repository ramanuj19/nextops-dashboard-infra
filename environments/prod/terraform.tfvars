rg = {
  prod-rg = {
    rg-name     = "prod-rg"
    rg-location = "South India"
  }
}

vnet = {
  prod-vnet = {
    vnet-name     = "prod-vnet"
    address_space = ["10.2.0.0/16"]
    rg-location   = "South India"
    rg-name       = "prod-rg"
  }
}

subnet = {
  prod-subnet = {
    subnet-name      = "prod-subnet"
    address_prefixes = ["10.2.1.0/24"]
    vnet-name        = "prod-vnet"
    rg-name          = "prod-rg"
  }
  prod-subnet-backend = {
    subnet-name      = "prod-subnet-backend"
    address_prefixes = ["10.2.2.0/24"]
    vnet-name        = "prod-vnet"
    rg-name          = "prod-rg"
  }
}

public_ip = {
  prod-public-ip = {
    pip-name              = "prod-public-ip"
    rg-location           = "South India"
    rg-name               = "prod-rg"
    pip-allocation-method = "Static"
  }
  prod-public-ip-backend = {
    pip-name              = "prod-public-ip-backend"
    rg-location           = "South India"
    rg-name               = "prod-rg"
    pip-allocation-method = "Static"
  }
}

vm = {
  prod_vm = {
    subnet-name               = "prod-subnet"
    vnet-name                 = "prod-vnet"
    rg-name                   = "prod-rg"
    rg-location               = "South India"
    pip-name                  = "prod-public-ip"
    nic-name                  = "prod-nic"
    nic-ipconfig-name         = "prod-nic-ipconfig"
    nic-private-ip-allocation = "Dynamic"
    vm-name                   = "prod-vm"
    vm-rg                     = "prod-rg"
    vm-size                   = "Standard_B4als_v2"
    vm-admin-username         = "adminuser"
    nsg-name                  = "prod-nsg"
    nsg-rule-name             = "AllowHTTP"
    nsg-rule-priority         = 110
    nsg-rule-port             = "80"
  }
  prod_vm_backend = {
    subnet-name               = "prod-subnet-backend"
    vnet-name                 = "prod-vnet"
    rg-name                   = "prod-rg"
    rg-location               = "South India"
    pip-name                  = "prod-public-ip-backend"
    nic-name                  = "prod-nic-backend"
    nic-ipconfig-name         = "prod-nic-ipconfig-backend"
    nic-private-ip-allocation = "Dynamic"
    vm-name                   = "prod-vm-backend"
    vm-rg                     = "prod-rg"
    vm-size                   = "Standard_B4als_v2"
    vm-admin-username         = "adminuser"
    nsg-name                  = "prod-nsg-backend"
    nsg-rule-name             = "AllowPort8000"
    nsg-rule-priority         = 120
    nsg-rule-port             = "8000"
  }
}
