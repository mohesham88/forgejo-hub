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

variable "database_instance_class" {
  description = "RDS PostgreSQL instance class."
  type        = string
  default     = "db.t4g.small"
}

variable "database_multi_az" {
  description = "Enable a standby RDS instance in another Availability Zone."
  type        = bool
  default     = false
}

variable "eks_node_instance_types" {
  description = "EC2 instance types for the EKS managed node group."
  type        = list(string)
  default     = ["t3.medium"]
}
