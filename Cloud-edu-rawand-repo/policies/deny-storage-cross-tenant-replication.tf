resource "azurerm_policy_definition" "deny_storage_cross_tenant_replication" {
  name         = "deny-storage-cross-tenant-replication"
  policy_type  = "Custom"
  mode         = "Indexed"
  display_name = "Deny Storage Accounts with cross-tenant replication enabled"
  description  = "Denies create/update of Storage Accounts where allowCrossTenantReplication is not explicitly false. Maps to CIS Foundations v6.0.0 recommendation 9.3.7 (Level 1)."

  metadata = jsonencode({
    version                = "1.0.0"
    category               = "Storage"
    cisBenchmark           = "Foundations v6.0.0"
    cisRecommendation      = "9.3.7"
    cisLevel               = "L1"
    builtInPolicyReference = "92a89a79-6c52-4a7e-a03f-61306fc49312"
  })

  parameters = jsonencode({
    effect = {
      type          = "String"
      metadata      = { displayName = "Effect", description = "Policy effect" }
      allowedValues = ["Audit", "Deny", "Disabled"]
      defaultValue  = var.policy_effect
    }
  })

  policy_rule = jsonencode({
    if = {
      allOf = [
        { field = "type", equals = "Microsoft.Storage/storageAccounts" },
        {
          anyOf = [
            { field = "Microsoft.Storage/storageAccounts/allowCrossTenantReplication", exists = false },
            { field = "Microsoft.Storage/storageAccounts/allowCrossTenantReplication", notEquals = "false" }
          ]
        }
      ]
    }
    then = { effect = "[parameters('effect')]" }
  })
}

resource "azurerm_subscription_policy_assignment" "deny_storage_cross_tenant_replication" {
  name                 = "deny-stg-cross-tenant"
  display_name         = azurerm_policy_definition.deny_storage_cross_tenant_replication.display_name
  policy_definition_id = azurerm_policy_definition.deny_storage_cross_tenant_replication.id
  subscription_id      = data.azurerm_subscription.current.id
  parameters           = jsonencode({ effect = { value = var.policy_effect } })

  non_compliance_message {
    content = "POLICY AFVIST: Storage Account har cross-tenant replication aktiveret. LØSNING: Sæt cross_tenant_replication_enabled = false i din Terraform-kode."
  }
}
