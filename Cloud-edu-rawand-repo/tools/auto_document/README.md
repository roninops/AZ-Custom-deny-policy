> [!IMPORTANT]
> **Legacy warning:**
> The updated workflows as of version 1.1.0 automatically runs the tool
[terraform-docs](https://github.com/terraform-docs/terraform-docs)
to generate the documentation and add it to the repository README.md file when
pull requests are made, making the scripts in this directory largely irrelevant.
However, we keep the scripts here in case we need them in the future.


## append_resources.js
This script will search the parent foldder for resources and data object and append them to the parent folder readme.md file in a markdown format.

Example:
| Resource | Name | Type |
| -------- | ---- | ---- |
|[azurerm_resource_group](https://registry.terraform.io/providers/hashicorp/azurerm/3.43.0/docs/resources/resource_group)|main-rg|resource|

| Data Object | Name | Type |
| ----------- | ---- | ---- |
|[azurerm_client_config](https://registry.terraform.io/providers/hashicorp/azurerm/3.43.0/docs/data-sources/client_config)|current|data|
|[azurerm_subscription](https://registry.terraform.io/providers/hashicorp/azurerm/3.43.0/docs/data-sources/subscription)|current|data|

<div style="text-align: right"><a href="#top">Back to Top</a></div>

## append_role_assignments.js

This script will traverse your project folders looking for role assignments and append them to the readme.md file in the parent folder.
A markdown table for each file containing role assignments will be created.

### Note : To handle markdown format, '/{' and '}' has been removed from string values.

Example:
### sandbox/main.tf

| Resource Reference Name | Scope | Role Definition Name | Principal ID |
| --- | --- | --- | --- |
| clic-sb-deploy-sp-cimt_nethub-ra | /subscriptions/6faba9d7-a8f7-407e-a2e1-de23cc18434b | Custom SP Forskerplatform deploy | module.sb-deploy-sp.deploy-sp-application_id |

<div style="text-align: right"><a href="#top">Back to Top</a></div>

## append_providers.js
This script will search the parent folder for required providers and append them to the parent folder readme.md file in a markdown format.

Example:
### Cloud-Template-TerraformSolution/main.tf

| Provider Name | Source | Version |
| --- | --- | --- |
| [azurerm](https://registry.terraform.io/providers/hashicorp/azurerm/3.43.0/docs) | hashicorp/azurerm | ~>3.43.0 |
| [azuread](https://registry.terraform.io/providers/hashicorp/azuread/2.36.0/docs) | hashicorp/azuread | ~>2.36.0 |

<div style="text-align: right"><a href="#top">Back to Top</a></div>


## get_provider_version.js
This is a small script that is used for generating link in other scripts.
The script has one argument, which is is providers you need the version value for.
It searches the parent folder for a 'required_providers' block, matches the argument with the blocks within the 'required_providers' block.
If it finds it, it extracts the 'version' parameter of the provider it has found.
The return value has been striped to only contain the version number, and if the value only contains one period, '.0' will be appended. E.g. '2.36.0', and not '~>2.36'.

Example:
node .\get_provider_version.js azurerm

This will return the striped value of the version parameter in the azurerm block in the required_providers block.

<div style="text-align: right"><a href="#top">Back to Top</a></div>

## append_modules.js
This script will traverse your project folders looking for role assignments and append them to the readme.md file in the parent folder.
A markdown table for each folder containing modules will be created.

Example:
### Cloud-Template-TerraformSolution/main.tf

| Provider Name | Source | Version |
| --- | --- | --- |
| [azurerm](https://registry.terraform.io/providers/hashicorp/azurerm/3.43.0/docs) | hashicorp/azurerm | ~>3.43.0 |
| [azuread](https://registry.terraform.io/providers/hashicorp/azuread/2.36.0/docs) | hashicorp/azuread | ~>2.36.0 |

<div style="text-align: right"><a href="#top">Back to Top</a></div>

## auto_document.js
This scirpt runs the following scripts:
append_providers.js
append_role_assignments.js
append_resources.js
append_modules.js

<div style="text-align: right"><a href="#top">Back to Top</a></div>
