module "sb-deploy-sp" {
  source                = "git::github.com/RegionH/Cloud-TfModule-Azure-ServicePrincipalForDeploy?ref=2.0.0"
  environment           = "SB"
  scope_subscription_id = "64c7e3de-eb49-4deb-9952-979724c9dba2" # ONLY change this if you use another subscription for your sandbox env
  subject_repo          = "Cloud-edu-rawand-repo"                                     # insert your GitHub repo name
  solution_id           = "Cloud-edu-rawand-repo"                                     # same as subject_repo
}

output "sb-deploy-sp-tfstate_container_name" { value = module.sb-deploy-sp.tfstate_container_name }
output "sb-deploy-sp-object_id" { value = module.sb-deploy-sp.deploy-sp-object_id }
output "sb-deploy-sp-application_id" { value = module.sb-deploy-sp.deploy-sp-application_id }
