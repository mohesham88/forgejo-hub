variable "name_prefix" {
  description = "Prefix used for resource names and tags."
  type        = string
}

variable "environment" {
  description = "Environment name used to distinguish this distribution."
  type        = string
}

variable "origin_domain_name" {
  description = "DNS hostname of the Kubernetes-created Forgejo ELB, without scheme or port."
  type        = string

  validation {
    condition     = can(regex("^[A-Za-z0-9.-]+$", var.origin_domain_name))
    error_message = "origin_domain_name must be a DNS hostname without a scheme, port, or path."
  }
}

variable "origin_http_port" {
  description = "HTTP port exposed by the Forgejo ELB."
  type        = number
  default     = 3000
}
