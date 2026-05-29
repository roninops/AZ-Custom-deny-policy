resource "azurerm_policy_set_definition" "cis_foundations_l1" {
  name         = "Enforce-CIS-Foundations-L1"
  policy_type  = "Custom"
  display_name = "Enforce CIS Foundations v6.0.0 — Level 1 baseline"
  description  = "Initiative bundling Deny policies satisfying CIS Microsoft Azure Foundations Benchmark v6.0.0 Level 1 baseline plus one CIS Database Services v2.0.0 recommendation. Denies non-compliant resource create/update operations."

  metadata = jsonencode({
    version       = "1.0.0"
    category      = "Regulatory Compliance"
    cisBenchmarks = ["Foundations v6.0.0", "Database Services v2.0.0"]
    cisLevel      = "L1"
  })

  parameters = jsonencode({
    effect-storage-tls = {
      type          = "String"
      defaultValue  = "Deny"
      allowedValues = ["Audit", "Deny", "Disabled"]
      metadata      = { displayName = "Effect for storage TLS policy" }
    }
    effect-storage-cross-tenant = {
      type          = "String"
      defaultValue  = "Deny"
      allowedValues = ["Audit", "Deny", "Disabled"]
      metadata      = { displayName = "Effect for storage cross-tenant replication" }
    }
    effect-keyvault-purge = {
      type          = "String"
      defaultValue  = "Deny"
      allowedValues = ["Audit", "Deny", "Disabled"]
      metadata      = { displayName = "Effect for keyvault purge protection" }
    }
    effect-keyvault-cert = {
      type          = "String"
      defaultValue  = "Deny"
      allowedValues = ["Audit", "Deny", "Disabled"]
      metadata      = { displayName = "Effect for cert validity" }
    }
    effect-sql-firewall = {
      type          = "String"
      defaultValue  = "Deny"
      allowedValues = ["Audit", "Deny", "Disabled"]
      metadata      = { displayName = "Effect for SQL firewall any-ip" }
    }
  })

  policy_definition_group {
    name         = "CIS_Azure_Foundations_6.0_8.3.5"
    display_name = "Key Vault Purge Protection"
    category     = "Key Vault"
  }

  policy_definition_group {
    name         = "CIS_Azure_Foundations_6.0_8.3.11"
    display_name = "Key Vault Certificate Validity"
    category     = "Key Vault"
  }

  policy_definition_group {
    name         = "CIS_Azure_Foundations_6.0_9.3.6"
    display_name = "Storage Minimum TLS Version"
    category     = "Storage"
  }

  policy_definition_group {
    name         = "CIS_Azure_Foundations_6.0_9.3.7"
    display_name = "Storage Cross Tenant Replication"
    category     = "Storage"
  }

  policy_definition_group {
    name         = "CIS_Azure_DatabaseServices_2.0"
    display_name = "SQL Server Firewall Restrictions"
    category     = "SQL"
  }

  policy_definition_reference {
    policy_definition_id = azurerm_policy_definition.deny_storage_minimum_tls.id
    reference_id         = "deny-storage-minimum-tls"
    parameter_values     = jsonencode({ effect = { value = "[parameters('effect-storage-tls')]" } })
    policy_group_names   = ["CIS_Azure_Foundations_6.0_9.3.6"]
  }

  policy_definition_reference {
    policy_definition_id = azurerm_policy_definition.deny_storage_cross_tenant_replication.id
    reference_id         = "deny-storage-cross-tenant-replication"
    parameter_values     = jsonencode({ effect = { value = "[parameters('effect-storage-cross-tenant')]" } })
    policy_group_names   = ["CIS_Azure_Foundations_6.0_9.3.7"]
  }

  policy_definition_reference {
    policy_definition_id = azurerm_policy_definition.deny_kv_without_purge_protection.id
    reference_id         = "deny-keyvault-without-purge-protection"
    parameter_values     = jsonencode({ effect = { value = "[parameters('effect-keyvault-purge')]" } })
    policy_group_names   = ["CIS_Azure_Foundations_6.0_8.3.5"]
  }

  policy_definition_reference {
    policy_definition_id = "/providers/Microsoft.Authorization/policyDefinitions/0a075868-4c26-42ef-914c-5bc007359560"
    reference_id         = "deny-keyvault-certificate-validity-over-12-months"
    parameter_values     = jsonencode({
      effect                  = { value = "[parameters('effect-keyvault-cert')]" }
      maximumValidityInMonths = { value = 12 }
    })
    policy_group_names = ["CIS_Azure_Foundations_6.0_8.3.11"]
  }

  policy_definition_reference {
    policy_definition_id = azurerm_policy_definition.deny_sql_firewall_allow_any_ip.id
    reference_id         = "deny-sql-firewall-allow-any-ip"
    parameter_values     = jsonencode({ effect = { value = "[parameters('effect-sql-firewall')]" } })
    policy_group_names   = ["CIS_Azure_DatabaseServices_2.0"]
  }
}

resource "azurerm_subscription_policy_assignment" "cis_foundations_l1" {
  name                 = "CIS-6.0-foundations-l1"
  display_name         = azurerm_policy_set_definition.cis_foundations_l1.display_name
  policy_definition_id = azurerm_policy_set_definition.cis_foundations_l1.id
  subscription_id      = data.azurerm_subscription.current.id
  parameters = jsonencode({
    effect-storage-tls          = { value = var.policy_effect }
    effect-storage-cross-tenant = { value = var.policy_effect }
    effect-keyvault-purge       = { value = var.policy_effect }
    effect-keyvault-cert        = { value = var.policy_effect }
    effect-sql-firewall         = { value = var.policy_effect }
  })
}
