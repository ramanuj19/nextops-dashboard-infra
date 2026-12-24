rg = {
  qa_rg = {
    name     = "qa-rg"
    location = "South India"
  }
}

vnet = {
  qa_vnet = {
    vnet_name          = "qa-vnet"
    vnet_address_space = ["10.1.0.0/16"]
    vnet_location      = "South India"
    vnet_rg            = "qa-rg"
  }
}

subnet = {
  qa_subnet = {
    subnet_name             = "qa-subnet"
    subnet_address_prefixes = ["10.1.1.0/24"]
    subnet_vnet             = "qa-vnet"
    subnet_rg               = "qa-rg"
  }
}

public_ip = {
  qa_public_ip = {
    public_ip_name              = "qa-public-ip"
    public_ip_location          = "South India"
    public_ip_rg                = "qa-rg"
    public_ip_allocation_method = "Static"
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
    vm-location               = "South India"
    vm-rg                     = "qa-rg"
    vm-nic                    = "qa-nic"
    vm-size                   = "Standard_B4als_v2"
    vm-os-disk-name           = "qa_os_disk"
    vm-os-disk-caching        = "ReadWrite"
    vm-os-disk-storage-type   = "Standard_LRS"
    vm-admin-username         = "adminuser"
    vm-admin-password         = "P@ssw0rd123!"
    nsg-name                  = "qa-nsg"
  }
}
