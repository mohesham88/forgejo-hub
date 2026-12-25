variable "aws_region" {
  description = "AWS region used by the provider. The OIDC provider itself is account-global."
  type        = string
  default     = "eu-north-1"
}
