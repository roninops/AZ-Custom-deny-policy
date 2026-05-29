resource "azurerm_policy_definition" "deny_storage_minimum_tls" {
  name         = "deny-storage-minimum-tls"
  policy_type  = "Custom"
  mode         = "Indexed"
  display_name = "Deny Storage Accounts without minimum TLS 1.2"
  description  = "Denies create/update of Storage Accounts where minimumTlsVersion is not at least TLS 1.2. Maps to CIS Microsoft Azure Foundations Benchmark v6.0.0 recommendation 9.3.6 (Level 1)."

  metadata = jsonencode({
    version                = "1.0.0"
    category               = "Storage"
    cisBenchmark           = "Foundations v6.0.0"
    cisRecommendation      = "9.3.6"
    cisLevel               = "L1"
    builtInPolicyReference = "fe83a0eb-a853-422d-aac2-1bffd182c5d0"
  })

  parameters = jsonencode({
    effect = {
      type          = "String"
      metadata      = { displayName = "Effect", description = "Policy effect — Deny in production, Audit for testing" }
      allowedValues = ["Audit", "Deny", "Disabled"]
      defaultValue  = var.policy_effect
    }
    allowedTlsVersions = {
      type         = "Array"
      metadata     = { displayName = "Allowed TLS Versions", description = "List of allowed TLS versions" }
      defaultValue = var.allowed_tls_versions
    }
  })

  policy_rule = jsonencode({
    if = {
      allOf = [
        { field = "type", equals = "Microsoft.Storage/storageAccounts" },
        {
          anyOf = [
            { field = "Microsoft.Storage/storageAccounts/minimumTlsVersion", exists = false },
            { field = "Microsoft.Storage/storageAccounts/minimumTlsVersion", notIn = "[parameters('allowedTlsVersions')]" }
          ]
        }
      ]
    }
    then = { effect = "[parameters('effect')]" }
  })
}

resource "azurerm_subscription_policy_assignment" "deny_storage_minimum_tls" {
  name                 = "deny-stg-min-tls"
  display_name         = azurerm_policy_definition.deny_storage_minimum_tls.display_name
  policy_definition_id = azurerm_policy_definition.deny_storage_minimum_tls.id
  subscription_id      = data.azurerm_subscription.current.id
  parameters = jsonencode({
    effect             = { value = var.policy_effect }
    allowedTlsVersions = { value = var.allowed_tls_versions }
  })

  non_compliance_message {
    content = "POLICY AFVIST: Storage Account har for lav TLS-version. LØSNING: Sæt min_tls_version = \"TLS1_2\" i din Terraform-kode."
  }
}
