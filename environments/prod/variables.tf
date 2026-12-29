variable "rg" {}
variable "vnet" {}
variable "subnet" {}
variable "public_ip" {}
variable "vm" {}

variable "vm_admin_password" {
  description = "Admin password for Linux VMs (set via TF_VAR_vm_admin_password or Key Vault)"
  type        = string
  sensitive   = true
}
