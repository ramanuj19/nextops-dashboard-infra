# NextOps Dashboard — Azure Infrastructure Pipeline & Terraform Modules

This repository holds the Terraform modules, per-environment configurations
(`dev`, `qa`, `prod`), and Azure DevOps pipeline (`infra-pipeline.yaml`) used to
provision Azure infrastructure for NextOps Dashboard. Using `hashicorp/azurerm`
`5.16.0`, the parent modules invoke reusable child modules to provision resource
groups, virtual networks, subnets, public IP addresses, network interfaces,
network security groups (with subnet associations), Ubuntu Linux virtual
machines, and Azure Database for PostgreSQL Flexible Servers.

## Repository structure

```text
Nextops-dashboard-UI/
|-- .gitignore
|-- infra-pipeline.yaml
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
    |-- azurerm_linux_virtual_machine/
    |   `-- main.tf
    `-- azurerm_postgresql_flexible_server/
        `-- main.tf
```

## Architecture diagram

```mermaid
flowchart TD
    TF[Terraform CLI / Azure Pipelines] --> Parent["Parent Modules (dev / qa / prod)"]
    Vars[terraform.tfvars] --> Parent

    subgraph Azure["Azure subscription"]
        RG[Resource Group]
        VNet[Virtual Network]
        Subnet["Subnets<br/>(app + backend)"]
        PIP["Public IPs<br/>(app + backend)"]

        subgraph VMMod["VM child module resources"]
            NIC[Network Interface]
            NSG["Network Security Group<br/>(AllowSSH 22, AllowHTTP 80)"]
            NSGAssoc[Subnet NSG Association]
            VM["Linux Virtual Machine<br/>(Ubuntu 22.04 LTS Gen2)"]
        end

        subgraph PGMod["PostgreSQL Flexible Server child module"]
            PG["PostgreSQL Flexible Server<br/>(v17, B_Standard_B2s)"]
            PGExt["Server Configuration<br/>(azure.extensions = PGCRYPTO)"]
            PGDB["Database<br/>(UTF8 / en_US.utf8)"]
            PGFW["Firewall Rule"]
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
        RG --> PG
        PG --> PGExt
        PG --> PGDB
        PG --> PGFW
    end

    Parent --> RG
    Parent --> VNet
    Parent --> Subnet
    Parent --> PIP
    Parent --> VMMod
    Parent --> PGMod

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

## Azure DevOps pipeline (`infra-pipeline.yaml`)

The pipeline runs on self-hosted agent pool `agentdevopsinsider` using the
Azure service connection `devopsinsider-svc`, and accepts an `environment`
parameter (`dev`, `qa`, or `prod`; defaults to `dev`).

```mermaid
flowchart LR
    Trigger["Push to main<br/>(or manual run on main / feature/code)"] --> Init[Terraform Init]
    Init --> Validate[Terraform Validate]
    Validate --> Fmt["Terraform Format Check<br/>(fmt -check -recursive)"]
    Fmt --> Plan["Terraform Plan<br/>(-var-file=terraform.tfvars)"]
    Plan --> Gate{"Manual Approval<br/>(main branch only)"}
    Gate -->|Approved| ApplyInit[Terraform Init]
    ApplyInit --> Apply["Terraform Apply<br/>(-var-file=terraform.tfvars -auto-approve)"]
    Apply --> State[Update remote tfstate]
    State --> Azure[Provision Azure resources]
```

### Trigger and branch behavior

- **Automatic trigger:** Only pushes to `main` trigger the pipeline automatically.
- **`Init_validate_plan` stage:** Runs on `refs/heads/main` and
  `refs/heads/feature/code` (manual run for `feature/code`). Any other branch
  skips all stages.
- **`Manual_Approval` and `Terraform_Apply` stages:** Run only on
  `refs/heads/main` after `Init_validate_plan` succeeds.
- **Approval timeout:** `ManualValidation@1` waits up to `1440` minutes (24 hours)
  and rejects on timeout.

> **Before pushing:** Always run `terraform fmt -recursive` locally so the
> `Terraform Format Check` stage passes.

## Parent and child modules

Each folder under `Parent_modules/` is an independent Terraform root that
declares six untyped input variables (`rg`, `vnet`, `subnet`, `public_ip`, `vm`,
and `postgresql_server` in `variables.tf`) and calls reusable child modules
under `Child_modules/`.

For example:

```hcl
module "postgresql_server" {
  source            = "../../Child_modules/azurerm_postgresql_flexible_server"
  postgresql_server = var.postgresql_server
  depends_on        = [module.rg]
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
| `azurerm_postgresql_flexible_server` | `azurerm_postgresql_flexible_server.postgresql`, `azurerm_postgresql_flexible_server_configuration.extensions`, `azurerm_postgresql_flexible_server_database.database`, `azurerm_postgresql_flexible_server_firewall_rule.fwrule` | `name`, `rg-name`, `rg-location`, `version`, `public_network_access_enabled`, `administrator_login`, `administrator_password`, `sku_name`, `storage_mb`, `db-name`, `firewall_rule_name`, `start_ip_address`, `end_ip_address` |

### Module defaults

**VM module** (`Child_modules/azurerm_linux_virtual_machine/main.tf`):

- **Password auth:** `disable_password_authentication = false`
- **OS disk:** `caching = "ReadWrite"`, `storage_account_type = "Standard_LRS"`
- **OS image:** `Canonical` / `0001-com-ubuntu-server-jammy` / `22_04-lts-gen2` / `latest`
- **NSG rules:** inbound TCP `Allow` from `*` to `*` for:
  - `AllowSSH` (priority `100`, port `22`)
  - `AllowHTTP` (priority `110`, port `80`)

**PostgreSQL module** (`Child_modules/azurerm_postgresql_flexible_server/main.tf`):

- **Extension allowlist:** `azure.extensions = "PGCRYPTO"`
- **Database settings:** `charset = "UTF8"`, `collation = "en_US.utf8"`
- **Network access:** Configured for public access (no `delegated_subnet_id` /
  `private_dns_zone_id` VNet integration)

### Deployment flow

1. `module.rg` creates the resource group(s).
2. `module.vnet` creates the virtual network(s) (`depends_on = [module.rg]`).
3. `module.public_ip` creates the app and backend public IPs (`depends_on = [module.rg]`).
4. `module.subnet` creates the app and backend subnets (`depends_on = [module.vnet]`).
5. `module.vm` waits for `module.subnet` and `module.public_ip`, looks up the
   subnet and public IP via data sources, creates the NIC, NSG, subnet NSG
   association, and Linux VM.
6. `module.postgresql_server` waits for `module.rg`, creates the Flexible
   Server, allowlists `PGCRYPTO`, creates the database, and adds the firewall
   rule.

## Environments

Each environment configures its values in `Parent_modules/<env>/terraform.tfvars`
(automatically loaded by Terraform):

| Environment | Region | VNet CIDR | Subnets (app / backend) | VM sizes (app / backend) | PostgreSQL server | PostgreSQL DB | State key |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `dev` | `Central India` | `10.0.0.0/16` | `10.0.1.0/24` / `10.0.2.0/24` | `Standard_B4als_v2` / `Standard_D2ls_v6` | `nextops-dev-psql-server` (`v17`, `B_Standard_B2s`, `32768` MB) | `nextops-dev-db` | `dev.tfstate` |
| `qa` | `South India` | `10.1.0.0/16` | `10.1.1.0/24` / `10.1.2.0/24` | `Standard_B4als_v2` / `Standard_B4als_v2` | `nextops-qa-psql-server` (`v17`, `B_Standard_B2s`, `32768` MB) | `nextops-qa-db` | `qa.tfstate` |
| `prod` | `South India` | `10.2.0.0/16` | `10.2.1.0/24` / `10.2.2.0/24` | `Standard_B4als_v2` / `Standard_B4als_v2` | `nextops-prod-psql-server` (`v17`, `B_Standard_B2s`, `32768` MB) | `nextops-prod-db` | `prod.tfstate` |

All public IPs use `Static` allocation.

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
- Self-hosted Azure DevOps agent pool (`agentdevopsinsider`) and service
  connection (`devopsinsider-svc`) for running `infra-pipeline.yaml`
- An existing resource group (`rg-terraform-backend`), storage account
  (`satfnextops2026`), and Blob Storage container (`tfstate`) for remote state
- Registered Azure resource provider `Microsoft.DBforPostgreSQL` (note:
  `azurerm` `5.x` does not auto-register resource providers by default)
- Permissions to manage Azure networking, VM, and PostgreSQL resources and
  read/write state blobs

Verify the tools:

```powershell
terraform version
az version
```

## Bootstrap remote backend (one-time)

Authenticate to Azure and create the remote state backend resources locally
before running the pipeline for the first time:

```powershell
az login
az account set --subscription "<subscription-id>"

az group create --name rg-terraform-backend --location "Central India"
az storage account create --name satfnextops2026 --resource-group rg-terraform-backend --location "Central India" --sku Standard_LRS --allow-blob-public-access false
az storage container create --name tfstate --account-name satfnextops2026

# Ensure the PostgreSQL provider is registered for azurerm 5.x
az provider register --namespace Microsoft.DBforPostgreSQL
```

## Common local workflow

Run Terraform formatting across the repository and target an environment
directory with `-chdir`:

```powershell
terraform fmt -recursive
terraform fmt -check -recursive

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

If migrating from local state or a different backend, run:

```powershell
terraform -chdir="Parent_modules/dev" init -migrate-state
```

## PostgreSQL post-deployment setup

Terraform provisions the Flexible Server, database, firewall rule, and
`azure.extensions = PGCRYPTO` allowlist. Application schema/tables (such as
`01-extensions.sql` and `02-telemetry.sql`) should be run separately via
pgAdmin 4, `psql`, or a database migration tool—not inside Terraform.

- **Host:** `<server-name>.postgres.database.azure.com` (e.g., `nextops-dev-psql-server.postgres.database.azure.com`)
- **Port:** `5432`
- **Database:** `nextops-dev-db` (or `nextops-qa-db` / `nextops-prod-db`)
- **SSL mode:** `Require` (`sslmode=require`)
- **Connection string format:**
  `postgresql://<ADMIN_USERNAME>:<PASSWORD>@<SERVER_NAME>.postgres.database.azure.com:5432/<DB_NAME>?sslmode=require`

Verify `pgcrypto` in pgAdmin Query Tool (or `psql`) connected to the target
database:

```sql
SHOW azure.extensions;
SELECT name, default_version, installed_version
FROM pg_available_extensions
WHERE name = 'pgcrypto';

CREATE EXTENSION IF NOT EXISTS pgcrypto;
SELECT gen_random_uuid();
```

## Known notes and security considerations

- **Plaintext credentials and `.gitignore`:** `vm-admin-password` and
  `administrator_password` are currently hardcoded in plaintext in each
  `terraform.tfvars` file, and `.gitignore` does not have an active `*.tfvars`
  pattern. Rotate committed passwords and move secrets to Azure Key Vault
  (read via `data "azurerm_key_vault_secret"` or linked Azure DevOps variable
  groups). Note that Terraform state still stores sensitive resource attributes,
  so lock down access to `satfnextops2026`.
- **Open PostgreSQL firewall rules:** `start_ip_address = "0.0.0.0"` and
  `end_ip_address = "255.255.255.255"` currently allow all public IPs in `dev`,
  `qa`, and `prod`. Restrict these to the backend VM public IP and/or developer
  client IPs (especially for `qa` and `prod`).
- **Wide-open NSG rules & SSH auth:** `AllowSSH` (port `22`) and `AllowHTTP`
  (port `80`) allow inbound traffic from `*`, and password authentication is
  enabled on the Linux VMs. Restrict source IP ranges and consider SSH key
  authentication where appropriate.
- **PostgreSQL `version = "17"` and SKU availability:** Verify that
  `B_Standard_B2s` and PostgreSQL version `17` are available in `Central India`
  (`dev`) and `South India` (`qa`, `prod`) for your subscription.
- **Pipeline plan artifact:** `infra-pipeline.yaml` runs `terraform apply` with
  `-auto-approve` against `-var-file=terraform.tfvars` rather than applying a
  saved `tfplan` artifact from the plan stage.
- **Unused `vm` tfvars attributes:** `vm-location`, `vm-nic`,
  `vm-os-disk-name`, `vm-os-disk-caching`, and `vm-os-disk-storage-type` are
  present in `terraform.tfvars` but not referenced by
  `Child_modules/azurerm_linux_virtual_machine/main.tf`.
- **No outputs defined:** None of the child or parent modules currently define
  `outputs.tf`.
