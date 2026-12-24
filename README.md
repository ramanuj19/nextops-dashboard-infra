# NextOps Dashboard — Azure Infrastructure Pipeline & Terraform Modules

This repository holds the Terraform modules and per-environment configurations
(`dev`, `qa`, `prod`) used to drive an Azure infrastructure CI/CD pipeline.
Using `hashicorp/azurerm` `5.16.0`, the parent modules invoke reusable child
modules to provision resource groups, virtual networks, subnets, public IP
addresses, network interfaces, network security groups (with subnet
associations), and Ubuntu Linux virtual machines.

> **Note:** This repository contains the Terraform infrastructure code only (no
> UI source code and no CI/CD pipeline YAML file is currently committed).

## Repository structure

```text
Nextops-dashboard-UI/
|-- .gitignore
|-- README.md
|-- Parent_modules/
|   |-- dev/
|   |   |-- main.tf
|   |   |-- providers.tf
|   |   |-- variables.tf
|   |   `-- terraform.tfvars
|   |-- qa/
|   |   |-- main.tf
|   |   |-- providers.tf
|   |   |-- variables.tf
|   |   `-- terraform.tfvars
|   `-- prod/
|       |-- main.tf
|       |-- providers.tf
|       |-- variables.tf
|       `-- terraform.tfvars
`-- Child_modules/
    |-- azurerm_resource_group/
    |   `-- main.tf
    |-- azurerm_virtual_network/
    |   `-- main.tf
    |-- azurerm_subnet/
    |   `-- main.tf
    |-- azurerm_public_ip/
    |   `-- main.tf
    `-- azurerm_linux_virtual_machine/
        `-- main.tf
```

## Architecture diagram

```mermaid
flowchart TD
    TF[Terraform CLI] --> Parent["Parent Modules (dev / qa / prod)"]
    Vars[terraform.tfvars] --> Parent

    subgraph Azure["Azure subscription"]
        RG[Resource Group]
        VNet[Virtual Network]
        Subnet[Subnet]
        PIP[Public IP]

        subgraph VMMod["VM child module resources"]
            NIC[Network Interface]
            NSG["Network Security Group<br/>(AllowSSH 22, AllowHTTP 80)"]
            NSGAssoc[Subnet NSG Association]
            VM["Linux Virtual Machine<br/>(Ubuntu 22.04 LTS Gen2)"]
        end

        RG --> VNet
        VNet --> Subnet
        RG --> PIP
        Subnet -.->|data lookup| NIC
        PIP -.->|data lookup| NIC
        Subnet -.->|data lookup| NSGAssoc
        NSG --> NSGAssoc
        NIC --> VM
        RG --> VM
    end

    Parent --> RG
    Parent --> VNet
    Parent --> Subnet
    Parent --> PIP
    Parent --> VMMod

    subgraph State["Azure remote backend (inline in providers.tf)"]
        Storage["Storage Account<br/>satfnextops2026"]
        Container["Container: tfstate"]
        DevState[dev.tfstate]
        QAState[qa.tfstate]
        ProdState[prod.tfstate]

        Storage --> Container
        Container --> DevState
        Container --> QAState
        Container --> ProdState
    end

    TF <-.->|Read / write state| State
```

## Infrastructure pipeline workflow

```mermaid
flowchart LR
    Trigger[Repo Push / PR] --> Auth[Azure Auth<br/>SP or Workload Identity]
    Auth --> SelectEnv["Target Environment<br/>dev / qa / prod"]
    SelectEnv --> Fmt[terraform fmt -check]
    Fmt --> Init[terraform init]
    Init --> Validate[terraform validate]
    Validate --> Plan[terraform plan -out=tfplan]
    Plan --> Gate{Approval Gate<br/>qa / prod}
    Gate -->|Approved| Apply[terraform apply tfplan]
    Gate -->|Rejected| Update[Update terraform.tfvars / modules]
    Update --> Trigger
    Apply --> State[Update remote tfstate]
    State --> Azure[Provision Azure resources]
```

Each pipeline run should target one environment root under `Parent_modules/`:

1. **Authenticate** to Azure using a service principal or workload identity via
   pipeline secrets / environment variables (`ARM_*` or `az login` task).
2. **Format & validate** the modules (`terraform fmt -check -recursive` and
   `terraform validate`).
3. **Initialize** the remote backend inline from `Parent_modules/<env>/providers.tf`
   (writes state to `satfnextops2026` / `tfstate` / `<env>.tfstate`).
4. **Plan** using the environment's `terraform.tfvars` (auto-loaded by
   Terraform) and save the plan artifact (`-out=tfplan`).
5. **Approve & apply** the saved plan artifact (`terraform apply tfplan`),
   using manual approval gates for `qa` and `prod`.

No pipeline YAML file is currently present in this repository; wire these
stages into your CI/CD platform (e.g., Azure Pipelines or GitHub Actions)
pointing `-chdir` at `Parent_modules/dev`, `Parent_modules/qa`, or
`Parent_modules/prod`.

## Parent and child modules

Each folder under `Parent_modules/` is an independent Terraform root that
declares five untyped input variables (`rg`, `vnet`, `subnet`, `public_ip`, and
`vm` in `variables.tf`) and calls reusable child modules under `Child_modules/`.

For example:

```hcl
module "rg" {
  source = "../../Child_modules/azurerm_resource_group"
  rg     = var.rg
}
```

### Child modules

All child modules iterate over their input map with `for_each`:

| Module | Resources / data sources | Expected input attributes |
| --- | --- | --- |
| `azurerm_resource_group` | `azurerm_resource_group.rg` | `rg-name`, `rg-location` |
| `azurerm_virtual_network` | `azurerm_virtual_network.vnet` | `vnet-name`, `address_space`, `rg-location`, `rg-name` |
| `azurerm_subnet` | `azurerm_subnet.subnet` | `subnet-name`, `rg-name`, `vnet-name`, `address_prefixes` |
| `azurerm_public_ip` | `azurerm_public_ip.public_ip` | `pip-name`, `rg-location`, `rg-name`, `pip-allocation-method` |
| `azurerm_linux_virtual_machine` | Data: `azurerm_subnet`, `azurerm_public_ip`<br/>Resources: `azurerm_network_interface`, `azurerm_linux_virtual_machine`, `azurerm_network_security_group`, `azurerm_subnet_network_security_group_association` | `subnet-name`, `vnet-name`, `rg-name`, `rg-location`, `pip-name`, `nic-name`, `nic-ipconfig-name`, `nic-private-ip-allocation`, `vm-name`, `vm-rg`, `vm-size`, `vm-admin-username`, `vm-admin-password`, `nsg-name` |

### VM module defaults

`Child_modules/azurerm_linux_virtual_machine/main.tf` defines these fixed
settings:

- **Password auth:** `disable_password_authentication = false`
- **OS disk:** `caching = "ReadWrite"`, `storage_account_type = "Standard_LRS"`
- **OS image:** `Canonical` / `0001-com-ubuntu-server-jammy` / `22_04-lts-gen2` / `latest`
- **NSG rules:** inbound TCP `Allow` from `*` to `*` for:
  - `AllowSSH` (priority `100`, port `22`)
  - `AllowHTTP` (priority `110`, port `80`)

### Deployment flow

1. `module.rg` creates the resource group(s).
2. `module.vnet` creates the virtual network(s) (with `depends_on = [module.rg]`
   in `dev`; omitted in `qa` and `prod`).
3. `module.public_ip` creates the public IP(s) (`depends_on = [module.rg]`).
4. `module.subnet` creates the subnet(s) (`depends_on = [module.vnet]`).
5. `module.vm` waits for `module.subnet` and `module.public_ip`, looks up the
   subnet and public IP via data sources, creates the NIC, NSG, subnet NSG
   association, and Linux VM.

## Environments

Each environment configures its values in `Parent_modules/<env>/terraform.tfvars`
(automatically loaded by Terraform):

| Environment | Region | VNet CIDR | Subnet CIDR | Public IP allocation | VM size | State key |
| --- | --- | --- | --- | --- | --- | --- |
| `dev` | `Central India` | `10.0.0.0/16` | `10.0.1.0/24` | `Static` | `Standard_B4als_v2` | `dev.tfstate` |
| `qa` | `South India` | `10.1.0.0/16` | `10.1.1.0/24` | `Static` | `Standard_B4als_v2` | `qa.tfstate` |
| `prod` | `South India` | `10.2.0.0/16` | `10.2.1.0/24` | `Static` | `Standard_B4als_v2` | `prod.tfstate` |

## Remote backend and provider

Each environment's `providers.tf` pins `hashicorp/azurerm` to `5.16.0` and
declares the `azurerm` backend directly inline (there are no separate
`*.backend.tfbackend` files):

- **Resource group:** `rg-terraform-backend`
- **Storage account:** `satfnextops2026`
- **Container:** `tfstate`
- **State key:** `dev.tfstate`, `qa.tfstate`, or `prod.tfstate`

Each environment maintains an independent state file in Azure Blob Storage.

## Prerequisites

- Terraform CLI
- Azure CLI
- An Azure subscription
- An existing resource group (`rg-terraform-backend`), storage account
  (`satfnextops2026`), and Blob Storage container (`tfstate`) for remote state
- Permissions to manage Azure networking/VM resources and read/write state blobs

Verify the tools:

```powershell
terraform version
az version
```

## Azure authentication

Authenticate to Azure before running Terraform:

```powershell
az login
az account set --subscription "<subscription-id>"
az account show
```

For CI/CD pipelines, authenticate with a service principal or workload identity
via environment variables or the pipeline's secret store rather than storing
credentials in Terraform files.

## Common workflow

Run Terraform with `-chdir` targeting the environment directory. Terraform
reads the inline backend configuration from `providers.tf` and automatically
loads `terraform.tfvars`:

```powershell
terraform -chdir="Parent_modules/dev" fmt -check -recursive
terraform -chdir="Parent_modules/dev" init
terraform -chdir="Parent_modules/dev" validate
terraform -chdir="Parent_modules/dev" plan
terraform -chdir="Parent_modules/dev" apply
```

Use `Parent_modules/qa` or `Parent_modules/prod` for QA and production:

```powershell
terraform -chdir="Parent_modules/qa" init
terraform -chdir="Parent_modules/qa" plan
terraform -chdir="Parent_modules/qa" apply
```

```powershell
terraform -chdir="Parent_modules/prod" init
terraform -chdir="Parent_modules/prod" plan
terraform -chdir="Parent_modules/prod" apply
```

To destroy only the selected environment (review the destroy plan first):

```powershell
terraform -chdir="Parent_modules/dev" plan -destroy
terraform -chdir="Parent_modules/dev" destroy
```

If migrating from a local state or a different backend, run:

```powershell
terraform -chdir="Parent_modules/dev" init -migrate-state
```

## Known discrepancies and security notes

The items below exist in the current code and should be reviewed before
deploying `qa` or `prod`:

- **Variable key mismatch in `qa` and `prod`:** `qa/terraform.tfvars` and
  `prod/terraform.tfvars` use different attribute names for `rg`, `vnet`,
  `subnet`, and `public_ip` (for example, `name`/`location`, `vnet_name`,
  `vnet_address_space`, `subnet_name`, `public_ip_name`) than the hyphenated
  keys expected by the child modules (`rg-name`, `rg-location`, `vnet-name`,
  `address_space`, `subnet-name`, `address_prefixes`, `pip-name`,
  `pip-allocation-method`). `dev/terraform.tfvars` matches the child modules.
- **Resource name mismatch in `prod`:** `prod/terraform.tfvars` defines
  underscore names (`prod_rg`, `prod_vnet`, `prod_subnet`, `prod_public_ip`) in
  the resource blocks, while its `vm` block looks up hyphenated names
  (`prod-rg`, `prod-vnet`, `prod-subnet`, `prod-public-ip`).
- **Missing `depends_on` on `vnet` in `qa` and `prod`:**
  `Parent_modules/dev/main.tf` sets `depends_on = [module.rg]` on `module "vnet"`,
  whereas `qa/main.tf` and `prod/main.tf` omit it.
- **Unused `vm` tfvars attributes:** `vm-location`, `vm-nic`,
  `vm-os-disk-name`, `vm-os-disk-caching`, and `vm-os-disk-storage-type` are
  present in `terraform.tfvars` but not referenced by
  `Child_modules/azurerm_linux_virtual_machine/main.tf`.
- **No outputs defined:** None of the child or parent modules currently define
  `outputs.tf`.
- **Sensitive values and `.gitignore`:** `vm-admin-password` is currently
  hardcoded in plaintext in each `terraform.tfvars` file, and `.gitignore` does
  not have an active `*.tfvars` pattern (only a comment). Treat credentials in
  `terraform.tfvars` as sensitive, rotate committed passwords, and pass secrets
  via environment variables or a secret manager (e.g., Azure Key Vault).
- **Network exposure and SSH auth:** `AllowSSH` (port `22`) and `AllowHTTP`
  (port `80`) allow inbound traffic from `*`, and password authentication is
  enabled on the Linux VM. Restrict source IP ranges and consider SSH key
  authentication where appropriate.
