# Microsoft.KeyVault.Data mode is not allowed for custom policy definitions in this tenant.
# Using the Microsoft built-in policy (ID: 0a075868-4c26-42ef-914c-5bc007359560) directly instead.
# CIS Foundations v6.0.0 recommendation 8.3.11 (Level 1)

resource "azurerm_subscription_policy_assignment" "deny_kv_cert_validity_over_12m" {
  name                 = "deny-kv-cert-12m"
  display_name         = "Deny Key Vault certificates with validity period greater than 12 months"
  policy_definition_id = "/providers/Microsoft.Authorization/policyDefinitions/0a075868-4c26-42ef-914c-5bc007359560"
  subscription_id      = data.azurerm_subscription.current.id
  parameters = jsonencode({
    maximumValidityInMonths = { value = var.maximum_cert_validity_months }
  })

}
