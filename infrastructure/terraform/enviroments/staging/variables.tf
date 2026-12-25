variable "environment" {
  type    = string
  default = "staging"
}

variable "cidr" {
  type    = string
  default = "10.0.0.0/16"
}

variable "azs" {
  type = list(string)
}

variable "efs_availability_zone" {
  description = "Availability Zone for the staging One Zone EFS file system."
  type        = string
  default     = "eu-north-1a"

  validation {
    condition     = contains(var.azs, var.efs_availability_zone)
    error_message = "efs_availability_zone must be one of the configured availability zones."
  }
}

variable "public_subnets" {
  type = list(string)
}

variable "private_subnets" {
  type = list(string)
}

variable "node_instances_type" {
  type    = list(string)
  default = ["t3.medium"]
}

variable "node_desired_size" {
  type    = number
  default = 2
}

variable "node_min_size" {
  type    = number
  default = 1
}

variable "node_max_size" {
  type    = number
  default = 2
}

variable "kubernetes_version" {
  type    = string
  default = "1.36"
}

variable "endpoint_public_access_cidrs" {
  type    = list(string)
  default = ["0.0.0.0/0"]
}

variable "database_engine_version" {
  type    = string
  default = "17.12"
}

variable "github_repository" {
  description = "GitHub repository allowed to deploy Forgejo, in owner/name form."
  type        = string
  default     = "mohesham88/forgejo-hub"
}

variable "github_oidc_provider_arn" {
  description = "Account-level GitHub Actions OIDC provider ARN from the account-identity Terraform stack."
  type        = string
}
