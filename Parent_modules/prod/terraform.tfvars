rg = {
  prod_rg = {
    name     = "prod_rg"
    location = "South India"
  }
}

vnet = {
  prod_vnet = {
    vnet_name          = "prod_vnet"
    vnet_address_space = ["10.2.0.0/16"]
    vnet_location      = "South India"
    vnet_rg            = "prod_rg"
  }
}

subnet = {
  prod_subnet = {
    subnet_name             = "prod_subnet"
    subnet_address_prefixes = ["10.2.1.0/24"]
    subnet_vnet             = "prod_vnet"
    subnet_rg               = "prod_rg"
  }
}

public_ip = {
  prod_public_ip = {
    public_ip_name              = "prod_public_ip"
    public_ip_location          = "South India"
    public_ip_rg                = "prod_rg"
    public_ip_allocation_method = "Static"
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
    vm-location               = "South India"
    vm-rg                     = "prod-rg"
    vm-nic                    = "prod-nic"
    vm-size                   = "Standard_B4als_v2"
    vm-os-disk-name           = "prod_os_disk"
    vm-os-disk-caching        = "ReadWrite"
    vm-os-disk-storage-type   = "Standard_LRS"
    vm-admin-username         = "adminuser"
    vm-admin-password         = "P@ssw0rd123!"
    nsg-name                  = "prod-nsg"
  }
}
