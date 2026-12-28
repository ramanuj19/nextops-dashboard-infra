rg = {
  qa-rg = {
    rg-name     = "qa-rg"
    rg-location = "Central India"
  }
}

vnet = {
  qa-vnet = {
    vnet-name     = "qa-vnet"
    address_space = ["10.1.0.0/16"]
    rg-location   = "Central India"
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
    rg-location           = "Central India"
    rg-name               = "qa-rg"
    pip-allocation-method = "Static"
  }
  qa-public-ip-backend = {
    pip-name              = "qa-public-ip-backend"
    rg-location           = "Central India"
    rg-name               = "qa-rg"
    pip-allocation-method = "Static"
  }
}

vm = {
  qa_vm = {
    subnet-name               = "qa-subnet"
    vnet-name                 = "qa-vnet"
    rg-name                   = "qa-rg"
    rg-location               = "Central India"
    pip-name                  = "qa-public-ip"
    nic-name                  = "qa-nic"
    nic-ipconfig-name         = "qa-nic-ipconfig"
    nic-private-ip-allocation = "Dynamic"
    vm-name                   = "qa-vm"
    vm-location               = "Central India"
    vm-rg                     = "qa-rg"
    vm-nic                    = "qa-nic"
    vm-size                   = "Standard_B2als_v2"
    vm-os-disk-name           = "qa_os_disk"
    vm-os-disk-caching        = "ReadWrite"
    vm-os-disk-storage-type   = "Standard_LRS"
    vm-admin-username         = "adminuser"
    vm-admin-password         = "P@ssw0rd123!"
    nsg-name                  = "qa-nsg"
  }
  /*
  qa_vm_backend = {
    subnet-name               = "qa-subnet-backend"
    vnet-name                 = "qa-vnet"
    rg-name                   = "qa-rg"
    rg-location               = "Central India"
    pip-name                  = "qa-public-ip-backend"
    nic-name                  = "qa-nic-backend"
    nic-ipconfig-name         = "qa-nic-ipconfig-backend"
    nic-private-ip-allocation = "Dynamic"
    vm-name                   = "qa-vm-backend"
    vm-location               = "Central India"
    vm-rg                     = "qa-rg"
    vm-nic                    = "qa-nic-backend"
    vm-size                   = "Standard_B4als_v2"
    vm-os-disk-name           = "qa_os_disk_backend"
    vm-os-disk-caching        = "ReadWrite"
    vm-os-disk-storage-type   = "Standard_LRS"
    vm-admin-username         = "adminuser"
    vm-admin-password         = "P@ssw0rd123!"
    nsg-name                  = "qa-nsg-backend"
  }
  */
}
/*
postgresql_server = {
  qa_pgsql_server = {
    name                          = "nextops-qa-psql-server"
    rg-name                       = "qa-rg"
    rg-location                   = "Central India"
    version                       = "17"
    public_network_access_enabled = true
    administrator_login           = "nextopsadmin"
    administrator_password        = "PassWord!"
    sku_name                      = "B_Standard_B2s"
    zone                          = "2"
    storage_mb                    = 32768
    db-name                       = "nextops-qa-db"
    start_ip_address              = "0.0.0.0"
    end_ip_address                = "255.255.255.255"
    firewall_rule_name            = "allow-self-hosted-agent"
  }
}
*/
