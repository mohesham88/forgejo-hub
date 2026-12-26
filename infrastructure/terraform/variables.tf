variable "aws_region" {
  description = "AWS region for the platform."
  type        = string
  default     = "eu-north-1"
}

variable "name_prefix" {
  description = "Short prefix used to name AWS resources."
  type        = string
  default     = "forgejo-hub"
}

variable "environment" {
  description = "Environment name used in resource names and tags."
  type        = string
  default     = "dev"
}

variable "cluster_version" {
  description = "Kubernetes version for the EKS cluster."
  type        = string
  default     = "1.36"
}

variable "cluster_endpoint_public_access_cidrs" {
  description = "IPv4 CIDRs allowed to reach the authenticated EKS API endpoint. Restrict this where possible."
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "github_repository" {
  description = "GitHub repository allowed to assume the deployment role, in owner/name form."
  type        = string
  default     = "mohesham88/forgejo-hub"
}

variable "vpc_cidr" {
  description = "CIDR range for the platform VPC."
  type        = string
  default     = "10.40.0.0/16"
}

variable "database_engine_version" {
  description = "PostgreSQL engine version."
  type        = string
  default     = "17.12"
}

variable "database_instance_class" {
  description = "RDS PostgreSQL instance class."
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

variable "database_backup_retention_period" {
  description = "RDS automated backup retention in days."
  type        = number
  default     = 1
}

variable "database_deletion_protection" {
  description = "Protect the RDS DB instance from accidental deletion."
  type        = bool
  default     = false
}

variable "database_final_snapshot_identifier" {
  description = "Unique identifier for the final RDS DB snapshot."
  type        = string
  default     = "forgejo-hub-dev-postgres-db-final"
}

variable "eks_node_instance_types" {
  description = "EC2 instance types for the EKS managed node group."
  type        = list(string)
  default     = ["t3.medium"]
}
