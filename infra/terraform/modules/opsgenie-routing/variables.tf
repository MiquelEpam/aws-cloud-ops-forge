variable "name_prefix" {
  type        = string
  description = "Prefix used for naming AWS resources."
}

variable "tags" {
  type        = map(string)
  description = "Common tags to apply."
  default     = {}
}

variable "opsgenie_api_key_ssm_param_name" {
  type        = string
  description = "SSM Parameter name that stores Opsgenie API key (SecureString recommended)."
}

variable "opsgenie_region" {
  type        = string
  description = "Opsgenie API region: us|eu."
  default     = "us"
}

variable "opsgenie_team" {
  type        = string
  description = "Optional Opsgenie team name responder."
  default     = ""
}

variable "opsgenie_priority" {
  type        = string
  description = "Opsgenie priority for created alerts (P1..P5)."
  default     = "P3"
}

variable "alarm_sns_topic_name_suffix" {
  type        = string
  description = "Suffix appended to name_prefix for the SNS topic."
  default     = "alerts"
}

variable "lambda_log_retention_days" {
  type        = number
  description = "CloudWatch Logs retention for the forwarder Lambda."
  default     = 30
}

