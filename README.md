# terraform-azurerm-secure-storage-account

[![Module CI](https://github.com/aalali1006-bot/terraform-azurerm-secure-storage-account/actions/workflows/ci.yml/badge.svg)](https://github.com/aalali1006-bot/terraform-azurerm-secure-storage-account/actions/workflows/ci.yml)
![Terraform >= 1.9](https://img.shields.io/badge/Terraform-%E2%89%A51.9-844FBA?logo=terraform&logoColor=white)
![AzureRM >= 4.0](https://img.shields.io/badge/AzureRM-%E2%89%A54.0-0078D4?logo=microsoftazure&logoColor=white)
[![License: MIT](https://img.shields.io/badge/License-MIT-22c55e.svg)](LICENSE)

A small Terraform module that creates an **Azure Storage Account that is secure by default**. You have to opt *in* to the unsafe options, not out of them – so the path of least resistance is the safe one.

## Why

Most storage-account misconfigurations are not decisions – they are defaults. Anonymous blob access, shared keys that end up in scripts, TLS 1.0, no soft delete: every one of these has to be switched off by hand on every new account. This module flips that: the defaults are hardened, and tests fail the build if someone weakens them.

## Usage

```hcl
module "storage" {
  source = "github.com/aalali1006-bot/terraform-azurerm-secure-storage-account"

  name                = "stsecureexample001"
  resource_group_name = azurerm_resource_group.main.name
  location            = azurerm_resource_group.main.location
  containers          = ["documents", "backups"]
}
```

See [`examples/basic`](examples/basic) for a complete example.

## Hardened defaults

| Control | Default | Opt out |
| :--- | :--- | :--- |
| Minimum TLS version | `TLS1_2` | not configurable |
| HTTPS-only traffic | enabled | not configurable |
| Anonymous blob access | disabled | not configurable |
| Container access | always `private` | not configurable |
| Shared-key authentication | disabled (use Entra ID RBAC) | `shared_access_key_enabled = true` |
| Public network access | disabled (private endpoint / IP rules) | `public_network_access_enabled = true` + `allowed_ip_addresses` |
| Blob versioning | enabled (overwrite / ransomware protection) | `versioning_enabled = false` |
| Blob + container soft delete | 14 days | `*_delete_retention_days` (1-365) |
| Replication | `ZRS` (zone-redundant) | `account_replication_type` |
| OAuth default for portal | `true` | – |

Inputs are validated (account name, container names, replication type, retention range), so mistakes fail at `terraform plan`, not in production.

## Testing

```bash
terraform init -backend=false
terraform test
```

The tests use a **mocked AzureRM provider** – no Azure subscription or credentials are needed. They assert the hardened defaults, that containers are private, and that invalid inputs are rejected.

CI runs `terraform fmt -check`, `validate` (module + example) and `terraform test` on every push and pull request.

## Inputs

| Name | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `name` | `string` | n/a | 3-24 lowercase alphanumeric characters, globally unique |
| `resource_group_name` | `string` | n/a | Resource group |
| `location` | `string` | n/a | Azure region |
| `account_replication_type` | `string` | `"ZRS"` | `LRS`, `ZRS`, `GRS`, `RAGRS`, `GZRS`, `RAGZRS` |
| `public_network_access_enabled` | `bool` | `false` | Public network access |
| `allowed_ip_addresses` | `set(string)` | `[]` | Allowed IPv4 / CIDR ranges |
| `shared_access_key_enabled` | `bool` | `false` | Account-key authentication |
| `versioning_enabled` | `bool` | `true` | Blob versioning |
| `blob_delete_retention_days` | `number` | `14` | Blob soft delete (1-365) |
| `container_delete_retention_days` | `number` | `14` | Container soft delete (1-365) |
| `containers` | `set(string)` | `[]` | Private blob containers |
| `tags` | `map(string)` | `{}` | Resource tags |

## Outputs

| Name | Description |
| :--- | :--- |
| `id` | Resource ID |
| `name` | Storage account name |
| `primary_blob_endpoint` | Primary blob endpoint (HTTPS) |
| `container_names` | Names of the created containers |

## Scope

This module covers the storage account itself. A production landing zone would additionally use a private endpoint + DNS zone, diagnostic settings into Log Analytics, Defender for Storage and customer-managed keys – those are intentionally left to composing modules.

> **Enabling CI:** copy [`ci/terraform-ci.yml`](ci/terraform-ci.yml) to `.github/workflows/ci.yml` once. The file is kept here because the first push was made by a GitHub App without the `workflows` permission.
