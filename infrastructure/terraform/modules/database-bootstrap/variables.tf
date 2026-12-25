variable "name_prefix" {
  type = string
}

variable "environment" {
  type = string
}

variable "oidc_provider_arn" {
  type = string
}

variable "oidc_issuer" {
  type = string
}

variable "cluster_resource_id" {
  type = string
}

variable "master_username" {
  type = string
}

variable "application_secret_arn" {
  type = string
}

variable "tags" {
  type = map(string)
}
