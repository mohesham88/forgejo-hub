variable "cluster_identifier" {
  description = "Unique identifier for the Aurora cluster."
  type        = string
}

variable "vpc_id" {
  description = "VPC where the Aurora cluster is deployed."
  type        = string
}

variable "subnet_ids" {
  description = "Private subnet IDs spanning at least two Availability Zones."
  type        = list(string)

  validation {
    condition     = length(var.subnet_ids) >= 2
    error_message = "Aurora requires subnets in at least two Availability Zones."
  }
}

variable "availability_zones" {
  description = "Availability Zones used by the Aurora DB instances."
  type        = list(string)

  validation {
    condition     = length(var.availability_zones) >= 2
    error_message = "Provide at least two Availability Zones for Aurora."
  }
}

variable "allowed_security_group_ids" {
  description = "Security groups permitted to connect to PostgreSQL."
  type        = list(string)
}

variable "engine_version" {
  description = "Aurora PostgreSQL engine version."
  type        = string
  default     = "17.12"
}

variable "database_name" {
  description = "Initial database created for the application."
  type        = string
  default     = "forgejo"
}

variable "master_username" {
  description = "Aurora cluster master username."
  type        = string
  default     = "forgejo"
}

variable "min_capacity" {
  description = "Minimum Serverless v2 capacity in ACUs; set to 0 to enable auto-pause."
  type        = number
  default     = 0

  validation {
    condition     = var.min_capacity >= 0 && floor(var.min_capacity * 2) == var.min_capacity * 2
    error_message = "min_capacity must be zero or a multiple of 0.5 ACU."
  }
}

variable "max_capacity" {
  description = "Maximum Serverless v2 capacity in ACUs."
  type        = number
  default     = 2

  validation {
    condition     = var.max_capacity >= 0.5 && floor(var.max_capacity * 2) == var.max_capacity * 2
    error_message = "max_capacity must be at least 0.5 ACU and a multiple of 0.5 ACU."
  }
}

variable "seconds_until_auto_pause" {
  description = "Idle duration before pausing, or null to disable auto-pause."
  type        = number
  default     = 300
  nullable    = true

  validation {
    condition     = var.seconds_until_auto_pause == null || (var.seconds_until_auto_pause >= 300 && var.seconds_until_auto_pause <= 86400)
    error_message = "seconds_until_auto_pause must be null or between 300 and 86400 seconds."
  }
}

variable "instance_count" {
  description = "Aurora Serverless v2 instances; production can use a writer and a reader."
  type        = number
  default     = 1

  validation {
    condition     = var.instance_count >= 1 && var.instance_count <= 15 && floor(var.instance_count) == var.instance_count
    error_message = "instance_count must be a whole number between 1 and 15."
  }
  validation {
    condition     = var.instance_count <= length(var.availability_zones)
    error_message = "instance_count must not exceed the number of availability_zones."
  }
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
  description = "Protect the Aurora cluster from accidental deletion."
  type        = bool
  default     = false
}

variable "skip_final_snapshot" {
  description = "Skip a final snapshot when deleting the cluster."
  type        = bool
  default     = true
}

variable "final_snapshot_identifier" {
  description = "Identifier for the final snapshot when skip_final_snapshot is false."
  type        = string
  default     = null
  nullable    = true
}

variable "tags" {
  type    = map(string)
  default = {}
}
