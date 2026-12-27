variable "environment" {
  type    = string
  default = "staging"
}

variable "forgejo_origin_domain_name" {
  description = "DNS hostname of the staging Forgejo ELB. Leave empty to create the distribution after the ELB exists."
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
  description = "PostgreSQL engine version."
  type        = string
  default     = "17.12"
}

variable "database_instance_class" {
  description = "RDS PostgreSQL instance class for staging."
  type        = string
  default     = "db.t4g.micro"
}

variable "database_allocated_storage" {
  description = "Initial RDS PostgreSQL storage in GiB."
  type        = number
  default     = 20
}

variable "database_max_allocated_storage" {
  description = "Maximum RDS PostgreSQL storage autoscaling limit in GiB."
  type        = number
  default     = 100
}

variable "database_final_snapshot_identifier" {
  description = "Unique identifier for the final staging database snapshot."
  type        = string
  default     = "forgejo-hub-staging-postgres-final"
}

variable "github_oidc_provider_arn" {
  description = "Account-level GitHub Actions OIDC provider ARN from the account-identity Terraform stack."
  type        = string
}

variable "github_actions_oidc_subject" {
  description = "Exact GitHub Actions OIDC subject for the staging GitHub Environment."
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
