variable "environment" {
  type    = string
  default = "prod"
}

variable "forgejo_origin_domain_name" {
  description = "DNS hostname of the production Forgejo ELB. Leave empty to create the distribution after the ELB exists."
  type        = string
  default     = ""

  validation {
    condition     = var.forgejo_origin_domain_name == "" || can(regex("^[A-Za-z0-9.-]+$", var.forgejo_origin_domain_name))
    error_message = "forgejo_origin_domain_name must be a DNS hostname without a scheme, port, or path."
  }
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
  description = "PostgreSQL engine version."
  type        = string
  default     = "17.12"
}

variable "database_instance_class" {
  description = "RDS PostgreSQL instance class for production."
  type        = string
  default     = "db.t4g.medium"
}

variable "database_allocated_storage" {
  description = "Initial RDS PostgreSQL storage in GiB."
  type        = number
  default     = 50
}

variable "database_max_allocated_storage" {
  description = "Maximum RDS PostgreSQL storage autoscaling limit in GiB."
  type        = number
  default     = 200
}

variable "database_final_snapshot_identifier" {
  description = "Unique identifier for the final production database snapshot."
  type        = string
  default     = "forgejo-hub-prod-postgres-db-final"
}

variable "github_oidc_provider_arn" {
  description = "Account-level GitHub Actions OIDC provider ARN from the account-identity Terraform stack."
  type        = string
}

variable "github_actions_oidc_subject" {
  description = "Exact GitHub Actions OIDC subject for the production GitHub Environment."
  type        = string

  validation {
    condition = (
      startswith(var.github_actions_oidc_subject, "repo:") &&
      endswith(var.github_actions_oidc_subject, ":environment:${var.environment}") &&
      !strcontains(var.github_actions_oidc_subject, "*")
    )
    error_message = "github_actions_oidc_subject must be an exact repository subject for this environment and must not contain wildcards."
  }
}