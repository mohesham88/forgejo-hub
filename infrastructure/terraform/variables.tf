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
  description = "Aurora PostgreSQL engine version."
  type        = string
  default     = "17.12"
}

variable "database_min_capacity" {
  description = "Aurora Serverless v2 minimum capacity in ACUs; zero enables auto-pause."
  type        = number
  default     = 0
}

variable "database_max_capacity" {
  description = "Aurora Serverless v2 maximum capacity in ACUs."
  type        = number
  default     = 2
}

variable "database_seconds_until_auto_pause" {
  description = "Idle duration before Aurora auto-pauses; null disables auto-pause."
  type        = number
  default     = 300
  nullable    = true
}

variable "database_instance_count" {
  description = "Number of Aurora Serverless v2 instances."
  type        = number
  default     = 1
}

variable "database_backup_retention_period" {
  description = "Aurora automated backup retention in days."
  type        = number
  default     = 1
}

variable "database_deletion_protection" {
  description = "Protect the Aurora cluster from accidental deletion."
  type        = bool
  default     = false
}

variable "database_skip_final_snapshot" {
  description = "Skip a final snapshot when deleting the Aurora cluster."
  type        = bool
  default     = true
}

variable "database_final_snapshot_identifier" {
  description = "Final snapshot identifier when deleting the Aurora cluster."
  type        = string
  default     = null
  nullable    = true
}

variable "eks_node_instance_types" {
  description = "EC2 instance types for the EKS managed node group."
  type        = list(string)
  default     = ["t3.medium"]
}
