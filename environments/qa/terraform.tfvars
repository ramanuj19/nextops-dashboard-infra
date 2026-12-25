rg = {
  qa-rg = {
    rg-name     = "qa-rg"
    rg-location = "South India"
  }
}

vnet = {
  qa-vnet = {
    vnet-name     = "qa-vnet"
    address_space = ["10.1.0.0/16"]
    rg-location   = "South India"
    rg-name       = "qa-rg"
  }
}

subnet = {
  qa-subnet = {
    subnet-name      = "qa-subnet"
    address_prefixes = ["10.1.1.0/24"]
    vnet-name        = "qa-vnet"
    rg-name          = "qa-rg"
  }
  qa-subnet-backend = {
    subnet-name      = "qa-subnet-backend"
    address_prefixes = ["10.1.2.0/24"]
    vnet-name        = "qa-vnet"
    rg-name          = "qa-rg"
  }
}

public_ip = {
  qa-public-ip = {
    pip-name              = "qa-public-ip"
    rg-location           = "South India"
    rg-name               = "qa-rg"
    pip-allocation-method = "Static"
  }
  qa-public-ip-backend = {
    pip-name              = "qa-public-ip-backend"
    rg-location           = "South India"
    rg-name               = "qa-rg"
    pip-allocation-method = "Static"
  }
}

vm = {
  qa_vm = {
    subnet-name               = "qa-subnet"
    vnet-name                 = "qa-vnet"
    rg-name                   = "qa-rg"
    rg-location               = "South India"
    pip-name                  = "qa-public-ip"
    nic-name                  = "qa-nic"
    nic-ipconfig-name         = "qa-nic-ipconfig"
    nic-private-ip-allocation = "Dynamic"
    vm-name                   = "qa-vm"
    vm-rg                     = "qa-rg"
    vm-size                   = "Standard_B4als_v2"
    vm-admin-username         = "adminuser"
    nsg-name                  = "qa-nsg"
    nsg-rule-name             = "AllowHTTP"
    nsg-rule-priority         = 110
    nsg-rule-port             = "80"
  }
  qa_vm_backend = {
    subnet-name               = "qa-subnet-backend"
    vnet-name                 = "qa-vnet"
    rg-name                   = "qa-rg"
    rg-location               = "South India"
    pip-name                  = "qa-public-ip-backend"
    nic-name                  = "qa-nic-backend"
    nic-ipconfig-name         = "qa-nic-ipconfig-backend"
    nic-private-ip-allocation = "Dynamic"
    vm-name                   = "qa-vm-backend"
    vm-rg                     = "qa-rg"
    vm-size                   = "Standard_B4als_v2"
    vm-admin-username         = "adminuser"
    nsg-name                  = "qa-nsg-backend"
    nsg-rule-name             = "AllowPort8000"
    nsg-rule-priority         = 120
    nsg-rule-port             = "8000"
  }
}
