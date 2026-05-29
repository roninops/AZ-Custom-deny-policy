- [1. Creating a new repository](#1-creating-a-new-repository)
  - [1.1 Create the repository](#11-create-the-repository)
  - [1.2 Enable the `main` ruleset](#12-enable-the-main-ruleset)
- [2. Creating deployment service principals](#2-creating-deployment-service-principals)
  - [2.1 Create a sandbox (SB) service principal](#21-create-a-sandbox-sb-service-principal)
  - [2.2 Create a production (PROD) service principal](#22-create-a-production-prod-service-principal)
- [3. Configure GitHub environments and variables](#3-configure-github-environments-and-variables)
  - [3.1 Configure `apply-guard` environment](#31-configure-apply-guard-environment)
  - [3.2 Configure `SB` environment](#32-configure-sb-environment)
  - [3.3 Configure `PROD` environment](#33-configure-prod-environment)
  - [3.4 Add repository variables](#34-add-repository-variables)
  - [3.4 Configuring other environments](#34-configuring-other-environments)
- [4. Deployment workflows](#4-deployment-workflows)
  - [4.1 Manual terraform {apply|destroy}](#41-manual-terraform-applydestroy)
  - [4.2 Terraform plan](#42-terraform-plan)
  - [4.3 Terraform apply](#43-terraform-apply)


# 1. Creating a new repository

## 1.1 Create the repository

1. Open the repository
[Shared-SelfService](https://github.com/RegionH/Shared-SelfService).
2. Go to the the
[*Issues*](https://github.com/RegionH/Shared-SelfService/issues) tab and click
*New issue*. Choose *Request repo creation* in the pop-up.
3. Fill in the required details:
   1. choose the `Cloud` *Area*,
   2. input a fitting *Topic*, for example `DAP` (multiple repositories can have this topic);
   3. input a *Project name*, for example `TestApp` (this should be unique within the topic);
   4. select the initial *Team* which gets write access to the repository
   (choose `Cloud-Admins` unless you have a reason not to),
   5. choose the `Cloud-Template-TerraformSolution` template.
4. Click create and wait for the *issueops-app* bot to create your repository.

Below is a example of creating a repository named *Cloud-Example-Solution*.

![create-repo-selfservice.png](/docs/img/create-repo-selfservice.png)

## 1.2 Enable the `main` ruleset

> [!IMPORTANT]
> After creating the repository, you must create a ruleset protecting the `main`
branch. This ensures that commits cannot be pushed directly to `main` and must
go through the pull request process instead. The ruleset is created by following
the steps below and can optionally be configured to require specific reviewers
(for example from CODEOWNERS), requiring status checks to pass, etc.


1. Go to to your repository's *Settings* and choose *Rules > Rulesets* in the left-side menu.
2. Click *New ruleset > New branch ruleset*.
3. Fill in the name `main` and set the *Enforcement status* to *Active*.
4. Add the target branch by clicking *Add target > Include by pattern* and
typing in `main`.
5. Enforce that changes are made via pull requests by ticking the *Require a
pull request before merging* box under *Rules*.
6. Optional: Configure the available rules to your liking.
7. Scroll down and click *Create*.


# 2. Creating deployment service principals

> [!NOTE]
> Creating the deployment service principals requires that your azure account
has access to the roles *Application Administrator* (to create service
principals), *Owner* on the azure subscription (check it in the *Azure Portal >
Access control* tab for the given subscription), and at least *Contributor* on
the storage account(s) containing terraform statefiles.
>
> You get these roles using
[privileged identity management](https://learn.microsoft.com/en-us/entra/id-governance/privileged-identity-management/)
by activating the role *Application Administrator* and the groups
`Sandbox Owner`, `Solutions-Dev Owner`, and `Solutions-Prod Owner`.

## 2.1 Create a sandbox (SB) service principal
1. Navigate to the folder `tools/service_principals/deploy/sandbox` and open the
[main.tf](/tools/service_principals/deploy/sandbox/main.tf) file.
2. Add the name of your GitHub repository to the `solution_id` and
`subject_repo` inputs.

Following the example repository from before, this looks like:

```hcl
module "sb-deploy-sp" {
  source                = "git::github.com/RegionH/Cloud-TfModule-Azure-ServicePrincipalForDeploy?ref=2.0.0"
  environment           = "SB"
  scope_subscription_id = "64c7e3de-eb49-4deb-9952-979724c9dba2" 
  subject_repo          = "Cloud-Example-Solution"
  solution_id           = "Cloud-Example-Solution"
}

output "sb-deploy-sp-tfstate_container_name" { value = module.sb-deploy-sp.tfstate_container_name }
output "sb-deploy-sp-object_id" { value = module.sb-deploy-sp.deploy-sp-object_id }
output "sb-deploy-sp-application_id" { value = module.sb-deploy-sp.deploy-sp-application_id }
```

3. Open the [backend.tf](/tools/service_principals/deploy/sandbox/backend.tf) file.
4. Add the name of your GitHub repository to the `key` input as specified in the file.

Following the example from before, this looks like:

```hcl
terraform {
  backend "azurerm" {
    subscription_id      = "64c7e3de-eb49-4deb-9952-979724c9dba2"
    resource_group_name  = "tf-state-backend-rg"
    storage_account_name = "tfbackendcimtsandboxstg"
    container_name       = "deploy-sp-statefile"
    key                  = "Cloud-Example-Solution-sb-deploy-sp.tfstate"
  }
}
```

5. Run `terraform init` and `terraform apply` in your shell.
6. Note the terraform outputs (get them by running `terraform output`).

## 2.2 Create a production (PROD) service principal
1. Navigate to the folder `tools/service_principals/deploy/non_sandbox` and open the
[main.tf](/tools/service_principals/deploy/non_sandbox/main.tf) file.
2. Add the name of your GitHub repository to the `solution_id` and
`subject_repo` inputs. 
3. Add the production azure subscription ID to the `scope_subscription_id`
input.

Following the example repository from before, this looks like:

```hcl
module "prod-deploy-sp" {
  source                = "git::github.com/RegionH/Cloud-TfModule-Azure-ServicePrincipalForDeploy?ref=2.0.0"
  environment           = "PROD"
  scope_subscription_id = "00000000-1111-2222-3333-ffffffffffff"
  subject_repo          = "Cloud-Example-Solution"
  solution_id           = "Cloud-Example-Solution"
}

output "prod-deploy-sp_tfstate_container_name" { value = module.prod-deploy-sp.tfstate_container_name }
output "prod-deploy-sp-object_id" { value = module.prod-deploy-sp.deploy-sp-object_id }
output "prod-deploy-sp-application_id" { value = module.prod-deploy-sp.deploy-sp-application_id }
```

4. Open the [backend.tf](/tools/service_principals/deploy/non_sandbox/backend.tf) file.
5. Add the name of your GitHub repository to the `key` input as specified in the file.

Following the example from before, this looks like:

```hcl
terraform {
  backend "azurerm" {
    subscription_id      = "f2a7dfca-4224-42db-a53d-3a008b18164a"
    resource_group_name  = "CIMT-P-terraform-state-rg"
    storage_account_name = "cimtpweterraformstatestg"
    container_name       = "deploy-sp-statefile"
    key                  = "Cloud-Example-Solution-deploy-sp.tfstate"
  }
}
```

6. Run `terraform init` and `terraform apply` in your shell.
7. Note the terraform outputs (get them by running `terraform output`).
8. Add the PROD subscription ID to the `subscription_id` variable in `parameters.json`

```
"subscription_id": {
    "SB": "64c7e3de-eb49-4deb-9952-979724c9dba2",
    "DEV": "",
    "TEST": "",
    "PROD": "your-subscription-id-here"
},
```


# 3. Configure GitHub environments and variables

> [!NOTE]
> In GitHub, environments can be found by going to your repository, clicking the
*Settings* tab, and choosing *Environments* in the left-side menu. Repository
variables can be found by choosing *Secrets and variables > Actions* and
clicking the *Variables* tab.

## 3.1 Configure `apply-guard` environment
1. Go to GitHub environments and click *New environment*.
2. Fill in the environment name `apply-guard` and click *Configure environment*.
3. Under *Deployment protection rules* tick the *Required reviewers* box
4. Add the team `RegionH/cloud-admins` as a required reviewer.
5. Click *Save protection rules*.

## 3.2 Configure `SB` environment
1. Go to GitHub environments and click *New environment*.
2. Fill in the environment name `SB` and click *Configure environment*.
3. Add two environment variables by clicking *Add environment variable* twice:
   1. Name: `AZURE_SUBSCRIPTION_ID` Value: `64c7e3de-eb49-4deb-9952-979724c9dba2`
   (CIMT-Test-Sandbox)
   2. Name: `AZURE_DEPLOY_SP_APPLICATION_ID` Value: `00000000-1111-2222-3333-ffffffffffff`
   (replace with the **sb-deploy-sp-application_id** output from section
   [2.1 create a sandbox (SB) service principal](#21-create-a-sandbox-sb-service-principal))

## 3.3 Configure `PROD` environment
1. Go to GitHub environments and click *New environment*.
2. Fill in the environment name `PROD` and click *Configure environment*.
3. Add two environment variables by clicking *Add environment variable* twice:
   1. Name: `AZURE_SUBSCRIPTION_ID` Value: `00000000-1111-2222-3333-ffffffffffff`
   (replace with your **production** subscription ID)
   2. Name: `AZURE_DEPLOY_SP_APPLICATION_ID` Value: `00000000-1111-2222-3333-ffffffffffff`
   (replace with the **prod-deploy-sp-application_id** output from section
   [2.2 create a production (PROD) service principal](#22-create-a-production-prod-service-principal))

## 3.4 Add repository variables
1. Go to GitHub repository variables.
2. Add four variables by clicking *New repository variable* four times:
   1. Name: `AZURE_TENANT_ID` Value: `421c9c18-32c7-4250-84e0-c1626f963b1f` (RegionH tenant ID)
   2. Name: `SOLUTION_ID` Value: `Cloud-Example-Solution` (replace with the verbatim name of your repository)
   3. Name: `AZURE_SUBSCRIPTION_ID` Value: `00000000-1111-2222-3333-ffffffffffff`
   (replace with your **production** subscription ID)
   4. Name: `AZURE_DEPLOY_SP_APPLICATION_ID` Value: `00000000-1111-2222-3333-ffffffffffff`
   (replace with the **prod-deploy-sp-application_id** output from section
   [2.2 create a production (PROD) service principal](#22-create-a-production-prod-service-principal))

If you followed **all** of the steps in these sections, the repository variables
should now look something like the screenshot below.

![repository-variables-example.png](/docs/img/repository-variables-example.png)

## 3.4 Configuring other environments
To configure other environments such as dev or test, follow the steps in sections
[2.2](#22-create-a-production-prod-service-principal) and [3.3](#33-configure-prod-environment),
replacing the terraform inputs and repository variables with those corresponding
to your environment. Note that the backend file stays the same as for the
production environment.

An example of adding a dev environment to the terraform configuration in
`tools/service_principals/deploy/non_sandbox/main.tf` can be seen here:

```hcl
# existing production service principal
module "prod-deploy-sp" {
  source                = "git::github.com/RegionH/Cloud-TfModule-Azure-ServicePrincipalForDeploy?ref=2.0.0"
  environment           = "PROD"
  scope_subscription_id = "00000000-1111-2222-3333-ffffffffffff"
  subject_repo          = "Cloud-Example-Solution"
  solution_id           = "Cloud-Example-Solution"
}

output "prod-deploy-sp_tfstate_container_name" { value = module.prod-deploy-sp.tfstate_container_name }
output "prod-deploy-sp-object_id" { value = module.prod-deploy-sp.deploy-sp-object_id }
output "prod-deploy-sp-application_id" { value = module.prod-deploy-sp.deploy-sp-application_id }

# added a DEV service principal
module "dev-deploy-sp" {
  source                = "git::github.com/RegionH/Cloud-TfModule-Azure-ServicePrincipalForDeploy?ref=2.0.0"
  environment           = "DEV"
  scope_subscription_id = "ffffffff-3333-2222-1111-000000000000"
  subject_repo          = "Cloud-Example-Solution"
  solution_id           = "Cloud-Example-Solution"
}

# note that also the output names AND values have been changed to say `dev`
output "dev-deploy-sp_tfstate_container_name" { value = module.dev-deploy-sp.tfstate_container_name }
output "dev-deploy-sp-object_id" { value = module.dev-deploy-sp.deploy-sp-object_id }
output "dev-deploy-sp-application_id" { value = module.dev-deploy-sp.deploy-sp-application_id }
```


# 4. Deployment workflows

> [!NOTE]
> Refer to the [Cloud-ReusableWorkflows](https://github.com/regionh/cloud-reusableworkflows)
repository if your solution requires other workflows than the defaults provided
in the template.

## 4.1 Manual terraform {apply|destroy}
The Manual terraform workflow is activated by manual dispatch and lets you run
`terraform apply` or `terraform destroy` from a branch against the selected
enviroment. The workflow will pause after running `terraform plan` and wait for
approval before running `terraform apply`, allowing you to review the planned
changes to the infrastructure before deploying (requires that you have followed
the steps in [section 3.1](#31-configure-apply-guard-environment)).

If the chosen environment is PROD it **only** runs `terraform plan` and skips the
`terraform apply` job completely.

Use this workflow to deploy infrastructure to sandbox, dev, or test, or to
create a terraform plan against prod to see the infrastructure changes without
creating a pull request first.

## 4.2 Terraform plan
The Terraform plan workflow is activated on pull requests to `main`. It
automatically runs `terraform plan` when a pull request is made, and posts the
contents of the terraform plan in a PR comment to be reviewed. The plan is
accepted and deployed by approving and merging the pull request.

This workflow also runs [`terraform fmt`](https://developer.hashicorp.com/terraform/cli/commands/fmt)
and [`terraform-docs`](https://github.com/terraform-docs/terraform-docs)
and commits any changes to the branch being pulled into main.

## 4.3 Terraform apply
The Terraform apply workflow is activated on push to `main`. It is meant to work
in conjunction with the [Terraform plan](#42-terraform-plan) workflow and
automatically runs `terraform apply` whenever a commit is made to the `main`
branch (i.e. when a pull request is merged).

This workflow can get annoying really quickly if you have not configured the
ruleset from section [1.2](#12-enable-the-main-ruleset) and instead allow pushes
directly to main, so configure the ruleset or ... (┛ಠ_ಠ)┛彡┻━┻
