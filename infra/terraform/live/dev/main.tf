terraform {
  required_version = ">= 1.6.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0"
    }
    archive = {
      source  = "hashicorp/archive"
      version = ">= 2.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

locals {
  name_prefix = "${var.project}-${var.environment}"
  tags = merge(var.tags, {
    Project     = var.project
    Environment = var.environment
    ManagedBy   = "Terraform"
  })
}

module "vpc" {
  source = "../../modules/vpc"

  name_prefix = local.name_prefix
  aws_region  = var.aws_region
  vpc_cidr    = var.vpc_cidr
  tags        = local.tags
}

module "opsgenie_routing" {
  source = "../../modules/opsgenie-routing"

  name_prefix                     = local.name_prefix
  tags                            = local.tags
  opsgenie_api_key_ssm_param_name = var.opsgenie_api_key_ssm_param_name
  opsgenie_region                 = var.opsgenie_region
  opsgenie_team                   = var.opsgenie_team
  opsgenie_priority               = var.opsgenie_priority
}

module "elk" {
  source = "../../modules/elk"

  name_prefix = local.name_prefix
  tags        = local.tags

  vpc_id     = module.vpc.vpc_id
  subnet_ids = module.vpc.private_subnet_ids

  # Limit access to your IP/corp CIDR (private ALB). Example:
  # allowed_ingress_cidrs = ["1.2.3.4/32"]
  allowed_ingress_cidrs = var.elk_allowed_ingress_cidrs
}

