# Runs completely offline: the AzureRM provider is mocked, no subscription needed.

mock_provider "azurerm" {
  mock_data "azurerm_client_config" {
    defaults = {
      tenant_id = "00000000-0000-0000-0000-000000000000"
    }
  }
}

variables {
  name                = "stsecuretest001"
  resource_group_name = "rg-test"
  location            = "germanywestcentral"
  containers          = ["documents"]
}

run "defaults_are_hardened" {
  command = plan

  assert {
    condition     = azurerm_storage_account.this.min_tls_version == "TLS1_2"
    error_message = "TLS 1.2 must be the minimum."
  }

  assert {
    condition     = azurerm_storage_account.this.https_traffic_only_enabled
    error_message = "HTTPS-only traffic must be enforced."
  }

  assert {
    condition     = !azurerm_storage_account.this.allow_nested_items_to_be_public
    error_message = "Anonymous blob access must be disabled."
  }

  assert {
    condition     = !azurerm_storage_account.this.shared_access_key_enabled
    error_message = "Shared-key authentication must be disabled by default."
  }

  assert {
    condition     = !azurerm_storage_account.this.public_network_access_enabled
    error_message = "Public network access must be disabled by default."
  }

  assert {
    condition     = azurerm_storage_account.this.blob_properties[0].versioning_enabled
    error_message = "Blob versioning must be enabled by default."
  }

  assert {
    condition     = azurerm_storage_account.this.blob_properties[0].delete_retention_policy[0].days >= 7
    error_message = "Soft delete retention should be at least 7 days."
  }

  assert {
    condition     = azurerm_storage_container.this["documents"].container_access_type == "private"
    error_message = "Containers must always be private."
  }
}

run "rejects_invalid_name" {
  command = plan

  variables {
    name = "Not-Valid-Name"
  }

  expect_failures = [var.name]
}

run "rejects_invalid_retention" {
  command = plan

  variables {
    blob_delete_retention_days = 400
  }

  expect_failures = [var.blob_delete_retention_days]
}
