rg = {
  prod-rg = {
    rg-name     = "prod-rg"
    rg-location = "Central India"
  }
}

vnet = {
  prod-vnet = {
    vnet-name     = "prod-vnet"
    address_space = ["10.2.0.0/16"]
    rg-location   = "Central India"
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
    rg-location           = "Central India"
    rg-name               = "prod-rg"
    pip-allocation-method = "Static"
  }
  prod-public-ip-backend = {
    pip-name              = "prod-public-ip-backend"
    rg-location           = "Central India"
    rg-name               = "prod-rg"
    pip-allocation-method = "Static"
  }
}

vm = {
  prod_vm = {
    subnet-name               = "prod-subnet"
    vnet-name                 = "prod-vnet"
    rg-name                   = "prod-rg"
    rg-location               = "Central India"
    pip-name                  = "prod-public-ip"
    nic-name                  = "prod-nic"
    nic-ipconfig-name         = "prod-nic-ipconfig"
    nic-private-ip-allocation = "Dynamic"
    vm-name                   = "prod-vm"
    vm-location               = "Central India"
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
  /*
  prod_vm_backend = {
    subnet-name               = "prod-subnet-backend"
    vnet-name                 = "prod-vnet"
    rg-name                   = "prod-rg"
    rg-location               = "Central India"
    pip-name                  = "prod-public-ip-backend"
    nic-name                  = "prod-nic-backend"
    nic-ipconfig-name         = "prod-nic-ipconfig-backend"
    nic-private-ip-allocation = "Dynamic"
    vm-name                   = "prod-vm-backend"
    vm-location               = "Central India"
    vm-rg                     = "prod-rg"
    vm-nic                    = "prod-nic-backend"
    vm-size                   = "Standard_B4als_v2"
    vm-os-disk-name           = "prod_os_disk_backend"
    vm-os-disk-caching        = "ReadWrite"
    vm-os-disk-storage-type   = "Standard_LRS"
    vm-admin-username         = "adminuser"
    vm-admin-password         = "P@ssw0rd123!"
    nsg-name                  = "prod-nsg-backend"
  }
  */
}
/*
postgresql_server = {
  prod_pgsql_server = {
    name                          = "nextops-prod-psql-server"
    rg-name                       = "prod-rg"
    rg-location                   = "Central India"
    version                       = "17"
    public_network_access_enabled = true
    administrator_login           = "nextopsadmin"
    administrator_password        = "PassWord!"
    sku_name                      = "B_Standard_B2s"
    zone                          = "2"
    storage_mb                    = 32768
    db-name                       = "nextops-prod-db"
    start_ip_address              = "0.0.0.0"
    end_ip_address                = "255.255.255.255"
    firewall_rule_name            = "allow-self-hosted-agent"
  }
}
*/
