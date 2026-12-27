output "vpc_id" {
  value = module.vpc.vpc_id
}

output "private_subnets" {
  value = module.vpc.private_subnets
}

output "public_subnets" {
  value = module.vpc.public_subnets
}

output "eks_cluster_name" {
  description = "Production EKS cluster name."
  value       = module.eks.cluster_name
}

output "forgejo_cloudfront_domain_name" {
  description = "CloudFront hostname for production Forgejo, or null until its ELB origin is configured."
  value       = try(module.forgejo_cloudfront[0].domain_name, null)
}

output "forgejo_root_url" {
  description = "Canonical HTTPS URL to set as FORGEJO_ROOT_URL in the prod GitHub Environment."
  value       = try("https://${module.forgejo_cloudfront[0].domain_name}/", null)
}

output "github_actions_role_arn" {
  description = "Set as the AWS_ROLE_ARN variable in the GitHub prod Environment."
  value       = aws_iam_role.github_actions.arn
}

output "external_secrets_role_arn" {
  description = "IAM role assumed by the production External Secrets Operator service account."
  value       = aws_iam_role.external_secrets.arn
}

output "eks_viewer_role_arn" {
  description = "Assume this IAM role to access the production EKS cluster with view-only permissions."
  value       = module.eks.viewer_role_arn
}

output "database_endpoint" {
  description = "RDS PostgreSQL endpoint hostname."
  value       = module.database.endpoint
}

output "database_secret_arn" {
  description = "RDS-managed Secrets Manager ARN for the administrative database password."
  value       = module.database.master_user_secret_arn
}

output "forgejo_database_secret_arn" {
  description = "Secrets Manager ARN for the dedicated Forgejo application database password."
  value       = aws_secretsmanager_secret.forgejo_database.arn
}

output "database_name" {
  description = "Database name used by Forgejo on the production PostgreSQL instance."
  value       = "forgejo"
}

output "forgejo_s3_bucket_name" {
  description = "Production S3 bucket for Forgejo object storage."
  value       = module.forgejo_storage.s3_bucket_name
}

output "forgejo_s3_role_arn" {
  description = "Production IAM role for Forgejo S3 access via IRSA."
  value       = module.forgejo_storage.forgejo_s3_role_arn
}

output "forgejo_efs_file_system_id" {
  description = "Production Regional EFS filesystem ID for Forgejo repositories."
  value       = module.forgejo_storage.efs_file_system_id
}