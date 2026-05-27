variable "name_prefix" {
  type        = string
  description = "Prefix used for naming AWS resources."
}

variable "aws_region" {
  type        = string
  description = "AWS region (used for AZ selection)."
}

variable "vpc_cidr" {
  type        = string
  description = "VPC CIDR block."
  default     = "10.0.0.0/16"
}

variable "public_subnet_cidrs" {
  type        = list(string)
  description = "Public subnet CIDRs."
  default     = ["10.0.0.0/24", "10.0.1.0/24"]
}

variable "private_subnet_cidrs" {
  type        = list(string)
  description = "Private subnet CIDRs."
  default     = ["10.0.10.0/24", "10.0.11.0/24"]
}

variable "tags" {
  type        = map(string)
  description = "Common tags to apply."
  default     = {}
}

