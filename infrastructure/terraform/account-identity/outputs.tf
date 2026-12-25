output "github_oidc_provider_arn" {
  description = "Account-level OIDC provider ARN to reference from staging and production IAM roles."
  value       = aws_iam_openid_connect_provider.github_actions.arn
}
