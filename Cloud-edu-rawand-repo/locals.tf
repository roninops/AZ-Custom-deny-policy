locals {
  prefix = "rawand"
  env    = "dev"

  tags = {
    source  = "Terraform"
    repo    = "https://github.com/RegionH/Cloud-edu-rawand-repo"
    version = "1.0.0"
    env     = "web-app template test"
  }

  names = {
    storage   = "${local.prefix}stg01"
    container = "container01"
    vnet      = "${local.prefix}-vnet"
    nsg       = "${local.prefix}-nsg"
    ddos      = "${local.prefix}-ddos"
  }

  address_space = ["10.0.0.0/16"]

  common_tags = {
    owner = "rawand"
    env   = local.env
  }
}

