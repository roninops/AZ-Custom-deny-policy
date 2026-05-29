resource "azurerm_policy_definition" "deny_kv_without_purge_protection" {
  name         = "deny-kv-without-purge-protection"
  policy_type  = "Custom"
  mode         = "All"
  display_name = "Deny Key Vaults without purge protection enabled"
  description  = "Denies create/update of Key Vaults where enablePurgeProtection is not true. Maps to CIS Foundations v6.0.0 recommendation 8.3.5 (Level 1)."

  metadata = jsonencode({
    version                = "1.0.0"
    category               = "Key Vault"
    cisBenchmark           = "Foundations v6.0.0"
    cisRecommendation      = "8.3.5"
    cisLevel               = "L1"
    builtInPolicyReference = "0b60c0b2-2dc2-4e1c-b5c9-abbed971de53"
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
        { field = "type", equals = "Microsoft.KeyVault/vaults" },
        {
          anyOf = [
            { field = "Microsoft.KeyVault/vaults/enablePurgeProtection", exists = false },
            { field = "Microsoft.KeyVault/vaults/enablePurgeProtection", notEquals = "true" }
          ]
        }
      ]
    }
    then = { effect = "[parameters('effect')]" }
  })
}

resource "azurerm_subscription_policy_assignment" "deny_kv_without_purge_protection" {
  name                 = "deny-kv-no-purge"
  display_name         = azurerm_policy_definition.deny_kv_without_purge_protection.display_name
  policy_definition_id = azurerm_policy_definition.deny_kv_without_purge_protection.id
  subscription_id      = data.azurerm_subscription.current.id
  parameters           = jsonencode({ effect = { value = var.policy_effect } })

  non_compliance_message {
    content = "POLICY AFVIST: Key Vault mangler purge protection. LØSNING: Sæt purge_protection_enabled = true i din Terraform-kode."
  }
}
