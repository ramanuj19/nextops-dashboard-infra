# nextops-dashboard-infra

[![Terraform Check](https://github.com/ramanuj19/nextops-dashboard-infra/actions/workflows/terraform-fmt.yml/badge.svg)](https://github.com/ramanuj19/nextops-dashboard-infra/actions/workflows/terraform-fmt.yml)
[![Modules](https://img.shields.io/badge/Modules-azure--tf--module--hub%20v1.0.0-7B42BC?logo=terraform&logoColor=white)](https://github.com/ramanuj19/azure-tf-module-hub)
[![Pipeline Kit](https://img.shields.io/badge/Templates-ado--infra--pipeline--kit-0078D7?logo=azuredevops&logoColor=white)](https://github.com/ramanuj19/ado-infra-pipeline-kit)

Multi-environment Azure infrastructure (`dev`, `qa`, `prod`) for **NextOps
Dashboard**. Uses centralized, version-pinned Terraform modules from
[`azure-tf-module-hub`](https://github.com/ramanuj19/azure-tf-module-hub) and
reusable Azure DevOps YAML templates from
[`ado-infra-pipeline-kit`](https://github.com/ramanuj19/ado-infra-pipeline-kit).

---

## Architecture

Each environment provisions a 2-tier Linux VM topology with isolated subnets and
NSG rules (no secrets committed in Git — `vm_admin_password` is injected via
`TF_VAR_vm_admin_password` / secret pipeline variable):

| Environment | Region | VNet CIDR | Frontend VM (`22`, `80`) | Backend VM (`22`, `8000`) | State Key |
| --- | --- | --- | --- | --- | --- |
| **`dev`** | `Central India` | `10.0.0.0/16` | `dev-vm` (`10.0.1.0/24`) | `dev-vm-backend` (`10.0.2.0/24`) | `dev.tfstate` |
| **`qa`** | `South India` | `10.1.0.0/16` | `qa-vm` (`10.1.1.0/24`) | `qa-vm-backend` (`10.1.2.0/24`) | `qa.tfstate` |
| **`prod`** | `South India` | `10.2.0.0/16` | `prod-vm` (`10.2.1.0/24`) | `prod-vm-backend` (`10.2.2.0/24`) | `prod.tfstate` |

---

## Running Locally

```powershell
$env:TF_VAR_vm_admin_password = "<strong-password>"
terraform -chdir="environments/dev" init
terraform -chdir="environments/dev" validate
terraform -chdir="environments/dev" plan
terraform -chdir="environments/dev" apply
```

## License

MIT — see [LICENSE](LICENSE).
