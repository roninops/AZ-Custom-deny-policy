# Cloud-edu-rawand-repo — Azure Governance med Terraform

**Preventive Azure Policy-kontroller implementeret som native Terraform-ressourcer**

Single subscription scope · CIS Foundations v6.0.0 · Deny enforcement · Version 1.0 · Maj 2026

---

## Oversigt

Dette repo implementerer fem custom Azure Policy-definitioner der dækker CIS Microsoft Azure Foundations Benchmark v6.0.0 Level 1. Alle policies er skrevet direkte som Terraform-ressourcer (`.tf`-filer) — ingen JSON-mellemlag. Policies deployes som en samlet initiative med Deny-enforcement og dækker storage, Key Vault og SQL.

Derudover indeholder root-konfigurationen base-infrastruktur og test-ressourcer med et FEJL/LØSNING-mønster der demonstrerer hvad der sker når en policy blokerer en deploy.

---

## Arkitektur

```
Azure Subscription
│
├── Policy Definitions (5x Deny)          ← subscription scope
│   ├── deny-storage-minimum-tls
│   ├── deny-storage-cross-tenant-replication
│   ├── deny-keyvault-without-purge-protection
│   ├── deny-keyvault-certificate-validity-over-12-months
│   └── deny-sql-firewall-allow-any-ip
│
├── Policy Initiative
│   └── Enforce-CIS-Foundations-L1        ← subscription scope
│
├── Policy Assignment                      ← subscription scope
│   └── enforce = true + dansk AFVIST/LØSNING-besked
│
└── rg-rawand (base infra + test)
    ├── VNet + subnet + NIC
    ├── Windows VM (sb-test-01-raw)
    └── Test-ressourcer (FEJL/LØSNING-mønster)
```

![Arkitektur](/docs/architecture.drawio.png)

---

## Repo-struktur

```
Cloud-edu-rawand-repo/
├── main.tf                     ← base infra + 5 test-scenarier (FEJL/LØSNING)
├── backend.tf                  ← azurerm backend med OIDC
├── provider.tf                 ← azurerm + azuread providers
├── variables.tf                ← alle input-variabler
├── locals.tf                   ← navngivning og fælles tags
├── terraform.tfvars.baseline   ← baseline-værdier til CI/CD
├── parameters.json             ← deploy-parametre
├── check.bat                   ← Windows-hjælpescript til validering
│
├── policies/                   ← separat Terraform-rod til policy-deploy
│   ├── deny-storage-minimum-tls.tf
│   ├── deny-storage-cross-tenant-replication.tf
│   ├── deny-keyvault-without-purge-protection.tf
│   ├── deny-keyvault-certificate-validity-over-12-months.tf
│   ├── deny-sql-firewall-allow-any-ip.tf
│   ├── initiative.tf           ← policy set + assignment
│   ├── main.tf                 ← deploy-vejledning
│   ├── backend.tf
│   ├── provider.tf
│   └── variables.tf
│
├── .checkov/                   ← custom Checkov-checks (shift-left)
│   ├── deny_storage_minimum_tls.py
│   ├── deny_storage_cross_tenant_replication.py
│   ├── deny_kv_without_purge_protection.py
│   ├── deny_kv_cert_validity_over_12m.py
│   └── deny_sql_firewall_any_ip.py
│
├── .github/workflows/
│   ├── policies-deploy.yml     ← deploy policies til Azure
│   ├── policy-check.yml        ← Checkov CI-gate
│   ├── prod-plan.yml           ← Terraform plan (base infra)
│   ├── prod-apply.yml          ← Terraform apply (base infra)
│   └── manual-terraform.yml    ← manuel workflow-trigger
│
├── docs/
│   ├── architecture.drawio.png
│   ├── getting_started.md
│   └── policy-mappings/
│
└── tools/
    ├── generate_tfvars_file.ps1
    ├── generate_tfvars_file.sh
    ├── auto_document/
    ├── governance/
    ├── rbac/
    └── service_principals/
```

---

## CIS-mapping

| Policy-fil | CIS Benchmark | Anbefaling | Level |
|---|---|---|---|
| `deny-storage-minimum-tls.tf` | Foundations v6.0.0 | 9.3.6 | L1 |
| `deny-storage-cross-tenant-replication.tf` | Foundations v6.0.0 | 9.3.7 | L1 |
| `deny-keyvault-without-purge-protection.tf` | Foundations v6.0.0 | 8.3.5 | L1 |
| `deny-keyvault-certificate-validity-over-12-months.tf` | Foundations v6.0.0 | 8.3.11 | L1 |
| `deny-sql-firewall-allow-any-ip.tf` | Database Services v2.0.0 | TBD | L1 |

---

## Quick start

### Forudsætninger

- Azure CLI (`az version`)
- Terraform >= 1.5
- Adgang til Azure-subscription med rettighed til at oprette Policy Definitions på subscription-niveau

### 1. Deploy policies

```bash
cd policies
terraform init -backend-config="resource_group_name=<rg-tfstate>" \
               -backend-config="storage_account_name=<sa-name>" \
               -backend-config="container_name=<container>" \
               -backend-config="key=policies.tfstate"

terraform plan  -var="subscription_id=<dit-subscription-id>"
terraform apply -var="subscription_id=<dit-subscription-id>"
```

### 2. Deploy base infrastruktur

```bash
# Fra repo-roden
terraform init
terraform plan  -var="subscription_id=<dit-subscription-id>" -var="env=SB"
terraform apply -var="subscription_id=<dit-subscription-id>" -var="env=SB"
```

### 3. Skift effect for alle policies

```bash
# Audit-tilstand til test
terraform apply -var="subscription_id=<id>" -var="policy_effect=Audit"

# Enforce igen
terraform apply -var="subscription_id=<id>" -var="policy_effect=Deny"
```

---

## Policy-arkitektur

Hver policy-fil indeholder to ressourcer:

1. `azurerm_policy_definition` — selve reglen med `policy_rule` og `parameters` kodet som `jsonencode()`-blokke direkte i Terraform
2. `azurerm_subscription_policy_assignment` — tildeler definitionen på subscription-niveau med `enforce = true` og en dansk AFVIST/LØSNING-besked

`initiative.tf` samler de fem policies i en `azurerm_policy_set_definition` og tildeler den som en samlet pakke.

**Eksempel på AFVIST-besked:**
```
POLICY AFVIST: Storage Account har for lav TLS-version.
LØSNING: Sæt min_tls_version = "TLS1_2" i din Terraform-kode.
```

---

## Test-scenarier (FEJL/LØSNING)

`main.tf` i roden indeholder fem test-blokke — én per policy. Hver blok har en `_fejl`-ressource og en udkommenteret `_loesning`-ressource.

**Demo-flow for TEST 1 (TLS):**

```hcl
# 1. Uncomment _fejl → terraform apply → blokeres af policy
resource "azurerm_storage_account" "test1_fejl" {
  min_tls_version = "TLS1_0"  # BRYDER POLICY
}

# 2. Comment _fejl ud, uncomment _loesning → terraform apply → oprettes
resource "azurerm_storage_account" "test1_loesning" {
  min_tls_version = "TLS1_2"  # COMPLIANT
}
```

Samme mønster gælder TEST 2–5 (Key Vault, SQL, cross-tenant, certifikat).

---

## Shift-left: Checkov custom checks

`.checkov/`-mappen indeholder fem Python-checks der spejler de fem Azure Policies. De kører lokalt og i CI inden Terraform-apply.

```bash
# Kør alle fem checks mod en .tf-fil
checkov \
  --file <din-fil>.tf \
  --framework terraform \
  --external-checks-dir .checkov \
  --check CKV_CUSTOM_STG_TLS_01,CKV_CUSTOM_STG_CROSS_01,CKV_CUSTOM_KV_PURGE_01,CKV_CUSTOM_KV_CERT_01,CKV_CUSTOM_SQL_01 \
  --compact
```

| Check-ID | Hvad den kontrollerer |
|---|---|
| `CKV_CUSTOM_STG_TLS_01` | `min_tls_version` = TLS1_2 |
| `CKV_CUSTOM_STG_CROSS_01` | `cross_tenant_replication_enabled` = false |
| `CKV_CUSTOM_KV_PURGE_01` | `purge_protection_enabled` = true |
| `CKV_CUSTOM_KV_CERT_01` | `validity_in_months` ≤ 12 |
| `CKV_CUSTOM_SQL_01` | Ingen firewall-regel med 0.0.0.0–255.255.255.255 |

---

## GitHub Actions workflows

| Workflow | Trigger | Hvad den gør |
|---|---|---|
| `policies-deploy.yml` | Manuel / push til `policies/` | Terraform init → plan → apply for `policies/` |
| `policy-check.yml` | Push + pull request | Kører Checkov med alle fem custom checks |
| `prod-plan.yml` | Manuel / pull request | Terraform plan for base-infrastruktur |
| `prod-apply.yml` | Manuel (efter plan) | Terraform apply for base-infrastruktur |
| `manual-terraform.yml` | Manuel dispatch | Kør vilkårlig Terraform-kommando |

Alle workflows bruger OIDC-login (`azure/login@v2`) — ingen client secrets gemmes i GitHub.

---

## Variables — policies/

| Variabel | Type | Default | Beskrivelse |
|---|---|---|---|
| `subscription_id` | `string` | — | Target subscription |
| `tenant_id` | `string` | RegionH tenant | Entra ID tenant |
| `policy_effect` | `string` | `"Deny"` | `Audit`, `Deny` eller `Disabled` |
| `allowed_tls_versions` | `list(string)` | `["TLS1_2","TLS1_3"]` | Tilladte TLS-versioner |
| `maximum_cert_validity_months` | `number` | `12` | Maks certifikatgyldighed i måneder |

---

## Relaterede repos

- **afslutningsprojekt** — modulær version af samme governance-løsning med JSON-policies, CI/CD pipeline og Checkov-fixtures til automatiseret test
