variable "identifier" {
  description = "Unique identifier for the PostgreSQL DB instance."
  type        = string
}

variable "vpc_id" {
  description = "VPC where the database is deployed."
  type        = string
}

variable "subnet_ids" {
  description = "Private subnets in at least two Availability Zones."
  type        = list(string)

  validation {
    condition     = length(var.subnet_ids) >= 2
    error_message = "The RDS DB subnet group must include subnets in at least two Availability Zones."
  }
}

variable "allowed_security_group_ids" {
  description = "Security groups permitted to connect to PostgreSQL."
  type        = list(string)
}

variable "engine_version" {
  description = "PostgreSQL engine version."
  type        = string
  default     = "17.12"
}

variable "instance_class" {
  description = "RDS PostgreSQL DB instance class."
  type        = string
}

variable "database_name" {
  description = "Database created for Forgejo."
  type        = string
  default     = "forgejo"
}

variable "master_username" {
  description = "Administrative database login used only to bootstrap the Forgejo application role."
  type        = string
  default     = "forgejo_admin"
}

variable "allocated_storage" {
  description = "Initial storage allocated to the DB instance, in GiB."
  type        = number
  default     = 20
}

variable "max_allocated_storage" {
  description = "Maximum storage RDS may allocate automatically, in GiB."
  type        = number
  default     = 100
}

variable "multi_az" {
  description = "Enable a synchronous standby DB instance in another Availability Zone."
  type        = bool
  default     = false
}

variable "backup_retention_period" {
  description = "Automated backup retention in days."
  type        = number
  default     = 1

  validation {
    condition     = var.backup_retention_period >= 1 && var.backup_retention_period <= 35
    error_message = "backup_retention_period must be between 1 and 35 days."
  }
}

variable "deletion_protection" {
  description = "Protect the DB instance from accidental deletion."
  type        = bool
  default     = false
}

variable "final_snapshot_identifier" {
  description = "Unique identifier for the final snapshot when the DB instance is deleted."
  type        = string
}

variable "tags" {
  type    = map(string)
  default = {}
}
