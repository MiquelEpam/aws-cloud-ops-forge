variable "name_prefix" {
  type        = string
  description = "Prefix used for naming AWS resources."
}

variable "tags" {
  type        = map(string)
  description = "Common tags to apply."
  default     = {}
}

variable "vpc_id" {
  type        = string
  description = "VPC ID where ELK will be deployed."
}

variable "subnet_ids" {
  type        = list(string)
  description = "Subnet IDs for the ECS service (private recommended)."
}

variable "allowed_ingress_cidrs" {
  type        = list(string)
  description = "CIDRs allowed to access Kibana/Elasticsearch (ALB)."
  default     = []
}

variable "elasticsearch_image" {
  type        = string
  description = "Docker image for Elasticsearch."
  default     = "docker.elastic.co/elasticsearch/elasticsearch:8.13.4"
}

variable "kibana_image" {
  type        = string
  description = "Docker image for Kibana."
  default     = "docker.elastic.co/kibana/kibana:8.13.4"
}

variable "cpu" {
  type        = number
  description = "Fargate task CPU units."
  default     = 1024
}

variable "memory" {
  type        = number
  description = "Fargate task memory (MiB)."
  default     = 2048
}

variable "create_log_ingest_lambda" {
  type        = bool
  description = "Create CloudWatch Logs subscription -> Elasticsearch ingest lambda."
  default     = false
}

variable "source_log_group_name" {
  type        = string
  description = "CloudWatch Log Group name to subscribe (required if create_log_ingest_lambda)."
  default     = ""
}

variable "lambda_log_retention_days" {
  type        = number
  description = "Retention in days for ingest lambda log group."
  default     = 30
}

