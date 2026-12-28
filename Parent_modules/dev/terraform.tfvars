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
  /*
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
    vm-location               = "Central India"
    vm-rg                     = "dev-rg"
    vm-nic                    = "dev-nic-backend"
    vm-size                   = "Standard_D2ls_v6"
    vm-os-disk-name           = "dev_os_disk_backend"
    vm-os-disk-caching        = "ReadWrite"
    vm-os-disk-storage-type   = "Standard_LRS"
    vm-admin-username         = "adminuser"
    vm-admin-password         = "P@ssw0rd123!"
    nsg-name                  = "dev-nsg-backend"
  }
  */
}
/*
postgresql_server = {
  dev_pgsql_server = {
    name                          = "nextops-dev-psql-server"
    rg-name                       = "dev-rg"
    rg-location                   = "Central India"
    version                       = "17"
    public_network_access_enabled = true
    administrator_login           = "nextopsadmin"
    administrator_password        = "PassWord!"
    sku_name                      = "GP_Standard_D2s_v5"
    zone                          = "2"
    storage_mb                    = 32768
    db-name                       = "nextops-dev-db"
    start_ip_address              = "0.0.0.0"
    end_ip_address                = "255.255.255.255"
    firewall_rule_name            = "allow-self-hosted-agent"
  }
}
*/
