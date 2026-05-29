# Policies er organiseret i individuelle .tf-filer i denne mappe.
# Alle policies deployes samlet med én terraform apply.
#
# Deploy:
#   terraform init
#   terraform plan  -var="subscription_id=<id>"
#   terraform apply -var="subscription_id=<id>"
#
# Skift effect for alle policies på én gang:
#   terraform apply -var="subscription_id=<id>" -var="policy_effect=Audit"
