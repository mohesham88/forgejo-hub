variable "environment" {
  type    = string
  default = "prod"
}

variable "cidr" {
  type    = string
  default = "10.0.0.0/16"
}

variable "azs" {
  type = list(string)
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
  description = "Trusted IPv4 CIDRs allowed to reach the public EKS API endpoint."
  type        = list(string)

  validation {
    condition     = length(var.endpoint_public_access_cidrs) > 0
    error_message = "Set at least one trusted CIDR for the production EKS API endpoint."
  }
}

variable "database_engine_version" {
  description = "Aurora PostgreSQL engine version."
  type        = string
  default     = "17.12"
}

variable "database_min_capacity" {
  description = "Aurora Serverless v2 minimum ACUs for the writer and reader."
  type        = number
  default     = 0.5
}

variable "database_max_capacity" {
  description = "Aurora Serverless v2 maximum ACUs for each instance."
  type        = number
  default     = 4
}

variable "database_final_snapshot_identifier" {
  description = "Identifier for the final Aurora snapshot on cluster deletion."
  type        = string
  default     = "forgejo-hub-prod-postgres-final"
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