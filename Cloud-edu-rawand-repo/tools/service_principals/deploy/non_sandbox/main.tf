module "prod-deploy-sp" {
  source                = "git::github.com/RegionH/Cloud-TfModule-Azure-ServicePrincipalForDeploy?ref=2.0.0"
  environment           = "PROD"
  scope_subscription_id = "" # insert the subscription_id for the production environment
  subject_repo          = "" # insert your GitHub repo name
  solution_id           = "" # same as subject_repo
}

output "prod-deploy-sp_tfstate_container_name" { value = module.prod-deploy-sp.tfstate_container_name }
output "prod-deploy-sp-object_id" { value = module.prod-deploy-sp.deploy-sp-object_id }
output "prod-deploy-sp-application_id" { value = module.prod-deploy-sp.deploy-sp-application_id }

/*
adding DEV or TEST environments can be done by uncommenting the configuration
below and replacing `env` with the corresponding environment

module "env-deploy-sp" {
  source                = "git::github.com/RegionH/Cloud-TfModule-Azure-ServicePrincipalForDeploy?ref=2.0.0"
  environment           = "" # either DEV or TEST
  scope_subscription_id = "" # insert the subscription_id for the production environment
  subject_repo          = "" # insert your GitHub repo name
  solution_id           = "" # same as subject_repo
}

output "env-deploy-sp_tfstate_container_name" { value = module.env-deploy-sp.tfstate_container_name }
output "env-deploy-sp-object_id" { value = module.env-deploy-sp.deploy-sp-object_id}
output "env-deploy-sp-application_id" {value = module.env-deploy-sp.deploy-sp-application_id}
*/
