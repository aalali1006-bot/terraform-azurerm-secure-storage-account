variable "name" {
  type        = string
  description = "Storage account name. 3-24 lowercase alphanumeric characters, globally unique."

  validation {
    condition     = can(regex("^[a-z0-9]{3,24}$", var.name))
    error_message = "The storage account name must be 3-24 characters long and contain only lowercase letters and numbers."
  }
}

variable "resource_group_name" {
  type        = string
  description = "Name of the resource group the storage account is created in."
}

variable "location" {
  type        = string
  description = "Azure region, e.g. germanywestcentral."
}

variable "account_replication_type" {
  type        = string
  description = "Replication strategy: LRS, ZRS, GRS, RAGRS, GZRS or RAGZRS."
  default     = "ZRS"

  validation {
    condition     = contains(["LRS", "ZRS", "GRS", "RAGRS", "GZRS", "RAGZRS"], var.account_replication_type)
    error_message = "account_replication_type must be one of LRS, ZRS, GRS, RAGRS, GZRS, RAGZRS."
  }
}

variable "public_network_access_enabled" {
  type        = bool
  description = "Allow access from the public internet. Hardened default is false – enable together with allowed_ip_addresses or a private endpoint."
  default     = false
}

variable "allowed_ip_addresses" {
  type        = set(string)
  description = "IPv4 addresses or CIDR ranges that may reach the account when public_network_access_enabled is true."
  default     = []
}

variable "shared_access_key_enabled" {
  type        = bool
  description = "Allow authentication with account keys. Keep false and use Entra ID (Azure RBAC) data plane roles instead."
  default     = false
}

variable "versioning_enabled" {
  type        = bool
  description = "Keep previous versions of every blob (protection against overwrite and ransomware)."
  default     = true
}

variable "blob_delete_retention_days" {
  type        = number
  description = "Soft-delete retention for blobs in days (1-365)."
  default     = 14

  validation {
    condition     = var.blob_delete_retention_days >= 1 && var.blob_delete_retention_days <= 365
    error_message = "blob_delete_retention_days must be between 1 and 365."
  }
}

variable "container_delete_retention_days" {
  type        = number
  description = "Soft-delete retention for containers in days (1-365)."
  default     = 14

  validation {
    condition     = var.container_delete_retention_days >= 1 && var.container_delete_retention_days <= 365
    error_message = "container_delete_retention_days must be between 1 and 365."
  }
}

variable "containers" {
  type        = set(string)
  description = "Blob containers to create. Container-level access is always private."
  default     = []

  validation {
    condition     = alltrue([for c in var.containers : can(regex("^[a-z0-9]([a-z0-9-]{1,61}[a-z0-9])?$", c))])
    error_message = "Container names must be 3-63 characters of lowercase letters, numbers and hyphens, starting and ending alphanumeric."
  }
}

variable "tags" {
  type        = map(string)
  description = "Tags applied to every resource."
  default     = {}
}
