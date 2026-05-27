variable "aws_region" {
  type        = string
  description = "AWS region to deploy to."
  default     = "eu-west-1"
}

variable "project" {
  type        = string
  description = "Project name used for naming."
  default     = "aws-cloud-ops-forge"
}

variable "environment" {
  type        = string
  description = "Environment name (dev/stage/prod)."
  default     = "dev"
}

variable "tags" {
  type        = map(string)
  description = "Extra tags."
  default     = {}
}

variable "vpc_cidr" {
  type        = string
  description = "VPC CIDR."
  default     = "10.0.0.0/16"
}

variable "elk_allowed_ingress_cidrs" {
  type        = list(string)
  description = "CIDRs allowed to access Kibana/Elasticsearch via internal ALB."
  default     = []
}

variable "opsgenie_api_key_ssm_param_name" {
  type        = string
  description = "SSM Parameter name containing Opsgenie API key."
}

variable "opsgenie_region" {
  type        = string
  description = "Opsgenie API region: us|eu."
  default     = "eu"
}

variable "opsgenie_team" {
  type        = string
  description = "Opsgenie team name responder (optional)."
  default     = "sre-demo"
}

variable "opsgenie_priority" {
  type        = string
  description = "Opsgenie priority for created alerts (P1..P5)."
  default     = "P3"
}

