variable "name_prefix" {
  type = string
}

variable "environment" {
  type = string
}

variable "vpc_id" {
  type = string
}

variable "private_route_table_ids" {
  description = "Private route tables for the S3 gateway endpoint."
  type        = set(string)

  validation {
    condition     = length(var.private_route_table_ids) > 0
    error_message = "At least one private route table is required for the S3 gateway endpoint."
  }
}

variable "efs_subnet_ids" {
  description = "Private subnets for EFS mount targets. Supply one subnet for One Zone EFS."
  type        = map(string)

  validation {
    condition     = length(var.efs_subnet_ids) > 0
    error_message = "At least one EFS mount-target subnet is required."
  }
}

variable "efs_availability_zone" {
  description = "Set for a One Zone file system; leave null for Regional EFS."
  type        = string
  default     = null
}

variable "eks_node_security_group_id" {
  type = string
}

variable "enable_automatic_backups" {
  type    = bool
  default = false
}

variable "oidc_provider_arn" {
  type = string
}

variable "oidc_issuer_url" {
  type = string
}

variable "service_account_namespace" {
  type    = string
  default = "forgejo"
}

variable "service_account_name" {
  type    = string
  default = "forgejo"
}

variable "tags" {
  type    = map(string)
  default = {}
}
