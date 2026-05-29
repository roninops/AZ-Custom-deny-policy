###############################################################################
# BASE INFRASTRUCTURE
###############################################################################

resource "azurerm_resource_group" "rg" {
  name     = var.rg_name
  location = var.location
}

resource "azurerm_virtual_network" "rawand_network" {
  name                = "rawand-network"
  address_space       = ["10.0.0.0/16"]
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
}

resource "azurerm_subnet" "rawand_subnet" {
  name                 = "internal"
  resource_group_name  = azurerm_resource_group.rg.name
  virtual_network_name = azurerm_virtual_network.rawand_network.name
  address_prefixes     = ["10.0.2.0/24"]
}

resource "azurerm_network_interface" "rawand_interface" {
  name                = "rawand-interface"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.rawand_subnet.id
    private_ip_address_allocation = "Dynamic"
  }
}

resource "azurerm_windows_virtual_machine" "rawand_vm" {
  name                = "sb-test-01-raw"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  size                = "Standard_F2"
  admin_username      = var.vm_admin_username
  admin_password      = var.vm_admin_password

  patch_assessment_mode     = "AutomaticByPlatform"
  provision_vm_agent        = true
  automatic_updates_enabled = true

  network_interface_ids = [azurerm_network_interface.rawand_interface.id]

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "MicrosoftWindowsServer"
    offer     = "WindowsServer"
    sku       = "2022-Datacenter"
    version   = "latest"
  }
}

resource "random_string" "suffix" {
  length  = 6
  upper   = false
  special = false
  numeric = true
}

data "azurerm_client_config" "current" {}

###############################################################################
# TEST 1 — deny-storage-minimum-tls
#
# Demo flow:
#   1. Uncomment FEJL → terraform apply → deny
#   2. Comment FEJL ud, uncomment LØSNING → terraform apply → oprettes
###############################################################################

/*
resource "azurerm_storage_account" "test1_fejl" {
  name                            = "tlsfejl${random_string.suffix.result}"
  resource_group_name             = azurerm_resource_group.rg.name
  location                        = azurerm_resource_group.rg.location
  account_tier                    = "Standard"
  account_replication_type        = "LRS"
  min_tls_version                 = "TLS1_0" # BRYDER DIN POLICY
  allow_nested_items_to_be_public = false     # COMPLIANT — RegionH Deny-CIS-SG1-v3
}
*/


resource "azurerm_storage_account" "test1_loesning" {
  name                             = "tlsok${random_string.suffix.result}"
  resource_group_name              = azurerm_resource_group.rg.name
  location                         = azurerm_resource_group.rg.location
  account_tier                     = "Standard"
  account_replication_type         = "LRS"
  min_tls_version                  = "TLS1_2" # COMPLIANT — din policy
  allow_nested_items_to_be_public  = false     # COMPLIANT — RegionH Deny-CIS-SG1-v3
}


###############################################################################
# TEST 2 — deny-keyvault-without-purge-protection
#
# Demo flow:
#   1. Uncomment FEJL → terraform apply → deny
#   2. Comment FEJL ud, uncomment LØSNING → terraform apply → oprettes
###############################################################################

/*
resource "azurerm_key_vault" "test2_fejl" {
  name                     = "kvfejl-${random_string.suffix.result}"
  resource_group_name      = azurerm_resource_group.rg.name
  location                 = azurerm_resource_group.rg.location
  tenant_id                = data.azurerm_client_config.current.tenant_id
  sku_name                 = "standard"
  purge_protection_enabled = false # BRYDER POLICY
}
*/

/*
resource "azurerm_key_vault" "test2_loesning" {
  name                     = "kvok-${random_string.suffix.result}"
  resource_group_name      = azurerm_resource_group.rg.name
  location                 = azurerm_resource_group.rg.location
  tenant_id                = data.azurerm_client_config.current.tenant_id
  sku_name                 = "standard"
  purge_protection_enabled = true # COMPLIANT
}
*/

###############################################################################
# TEST 3 — deny-sql-firewall-allow-any-ip
#
# Demo flow:
#   1. Uncomment SQL Server → terraform apply
#   2. Uncomment FEJL firewall rule → terraform apply → deny
#   3. Comment FEJL ud, uncomment LØSNING → terraform apply → oprettes
###############################################################################


resource "random_password" "sql_admin" {
  length      = 24
  special     = true
  min_special = 2
  min_upper   = 2
  min_lower   = 2
  min_numeric = 2
}

resource "azurerm_mssql_server" "test3_server" {
  name                         = "sqltest-${random_string.suffix.result}"
  resource_group_name          = azurerm_resource_group.rg.name
  location                     = azurerm_resource_group.rg.location
  version                      = "12.0"
  administrator_login          = "sqladmin"
  administrator_login_password = random_password.sql_admin.result
}



resource "azurerm_mssql_firewall_rule" "test3_fejl" {
  name             = "AllowAnyIp"
  server_id        = azurerm_mssql_server.test3_server.id
  start_ip_address = "0.0.0.0"
  end_ip_address   = "255.255.255.255" # BRYDER POLICY
}


/*
resource "azurerm_mssql_firewall_rule" "test3_loesning" {
  name             = "AllowMyOffice"
  server_id        = azurerm_mssql_server.test3_server.id
  start_ip_address = "85.218.123.45"
  end_ip_address   = "85.218.123.45" # COMPLIANT
}
*/

###############################################################################
# TEST 4 — deny-storage-cross-tenant-replication
#
# Demo flow:
#   1. Uncomment FEJL → terraform apply → deny
#   2. Comment FEJL ud, uncomment LØSNING → terraform apply → oprettes
###############################################################################

/*
resource "azurerm_storage_account" "test4_fejl" {
  name                             = "ctrfejl${random_string.suffix.result}"
  resource_group_name              = azurerm_resource_group.rg.name
  location                         = azurerm_resource_group.rg.location
  account_tier                     = "Standard"
  account_replication_type         = "LRS"
  cross_tenant_replication_enabled = true  # BRYDER DIN POLICY
  allow_nested_items_to_be_public  = false # COMPLIANT — RegionH Deny-CIS-SG1-v3
}
*/

/*
resource "azurerm_storage_account" "test4_loesning" {
  name                             = "ctrok${random_string.suffix.result}"
  resource_group_name              = azurerm_resource_group.rg.name
  location                         = azurerm_resource_group.rg.location
  account_tier                     = "Standard"
  account_replication_type         = "LRS"
  cross_tenant_replication_enabled = false # COMPLIANT — din policy
  allow_nested_items_to_be_public  = false # COMPLIANT — RegionH Deny-CIS-SG1-v3
}
*/

###############################################################################
# TEST 5 — deny-keyvault-certificate-validity-over-12-months
#
# OBS: Microsoft.KeyVault.Data-mode — policyen evalueres når certifikatet
# oprettes inde i vaulten, ikke ved oprettelse af vaulten.
#
# Forudsætning: SP skal have "Key Vault Certificates Officer"-rollen på vaulten.
#
# Demo flow:
#   1. Uncomment baseline vault → terraform apply
#   2. Uncomment FEJL certifikat → terraform apply → deny
#   3. Comment FEJL ud, uncomment LØSNING → terraform apply → oprettes
#   Husk: Key Vault med purge protection har 90 dages soft-delete — kan ikke
#   slettes med det samme efter demo.
###############################################################################

/*
resource "azurerm_key_vault" "test5_vault" {
  name                       = "kvcert-${random_string.suffix.result}"
  resource_group_name        = azurerm_resource_group.rg.name
  location                   = azurerm_resource_group.rg.location
  tenant_id                  = data.azurerm_client_config.current.tenant_id
  sku_name                   = "standard"
  purge_protection_enabled   = true
  soft_delete_retention_days = 7
  # Azure RBAC er påkrævet for at Microsoft.KeyVault.Data-mode policies evalueres
  enable_rbac_authorization  = true
}

resource "azurerm_role_assignment" "test5_cert_officer" {
  scope                = azurerm_key_vault.test5_vault.id
  role_definition_name = "Key Vault Certificates Officer"
  principal_id         = data.azurerm_client_config.current.object_id
}



resource "azurerm_key_vault_certificate" "test5_fejl" {
  name         = "cert-fejl"
  key_vault_id = azurerm_key_vault.test5_vault.id

  certificate_policy {
    issuer_parameters { name = "Self" }
    key_properties {
      exportable = true
      key_size   = 2048
      key_type   = "RSA"
      reuse_key  = false
    }
    secret_properties { content_type = "application/x-pkcs12" }
    x509_certificate_properties {
      subject            = "CN=testcert"
      validity_in_months = 24 # BRYDER POLICY (max 12)
      key_usage          = ["digitalSignature"]
    }
  }
}

*/
/*
resource "azurerm_key_vault_certificate" "test5_loesning" {
  name         = "cert-loesning"
  key_vault_id = azurerm_key_vault.test5_vault.id

  certificate_policy {
    issuer_parameters { name = "Self" }
    key_properties {
      exportable = true
      key_size   = 2048
      key_type   = "RSA"
      reuse_key  = false
    }
    secret_properties { content_type = "application/x-pkcs12" }
    x509_certificate_properties {
      subject            = "CN=testcert"
      validity_in_months = 12 # COMPLIANT
      key_usage          = ["digitalSignature"]
    }
  }
}
*/
