resource "azurerm_policy_definition" "deny_sql_firewall_allow_any_ip" {
  name         = "deny-sql-firewall-allow-any-ip"
  policy_type  = "Custom"
  mode         = "Indexed"
  display_name = "Deny SQL Server firewall rules allowing ingress from any IP"
  description  = "Denies create/update of Azure SQL Server firewall rules where startIpAddress=0.0.0.0 and endIpAddress=255.255.255.255 (allows ingress from any internet IP). Maps to CIS Microsoft Azure Database Services Benchmark v2.0.0."

  metadata = jsonencode({
    version           = "1.0.0"
    category          = "SQL"
    cisBenchmark      = "Database Services v2.0.0"
    cisRecommendation = "TBD — verify against Database Services v2.0.0 PDF"
    cisLevel          = "L1"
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
        { field = "type", equals = "Microsoft.Sql/servers/firewallRules" },
        { field = "Microsoft.Sql/servers/firewallRules/startIpAddress", equals = "0.0.0.0" },
        { field = "Microsoft.Sql/servers/firewallRules/endIpAddress", equals = "255.255.255.255" }
      ]
    }
    then = { effect = "[parameters('effect')]" }
  })
}

resource "azurerm_subscription_policy_assignment" "deny_sql_firewall_allow_any_ip" {
  name                 = "deny-sql-fw-any-ip"
  display_name         = azurerm_policy_definition.deny_sql_firewall_allow_any_ip.display_name
  policy_definition_id = azurerm_policy_definition.deny_sql_firewall_allow_any_ip.id
  subscription_id      = data.azurerm_subscription.current.id
  parameters           = jsonencode({ effect = { value = var.policy_effect } })

  non_compliance_message {
    content = "POLICY AFVIST: SQL firewall-regel tillader alle IP-adresser (0.0.0.0-255.255.255.255). LØSNING: Begræns til specifikke IP-adresser i start_ip_address og end_ip_address."
  }
}
