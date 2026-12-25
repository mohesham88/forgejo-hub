output "vpc_id" {
  value = module.vpc.vpc_id
}

output "private_subnets" {
  value = module.vpc.private_subnets
}

output "public_subnets" {
  value = module.vpc.public_subnets
}

output "eks_viewer_role_arn" {
  description = "Assume this IAM role to access the staging EKS cluster with view-only permissions."
  value       = module.eks.viewer_role_arn
}

output "eks_cluster_name" {
  description = "Staging EKS cluster name."
  value       = module.eks.cluster_name
}

output "database_endpoint" {
  description = "Aurora PostgreSQL writer endpoint."
  value       = aws_cloudformation_stack.database.outputs["DatabaseEndpoint"]
}

output "database_secret_arn" {
  description = "Aurora-managed master secret ARN, used only for database administration."
  value       = aws_cloudformation_stack.database.outputs["DatabaseSecretArn"]
}

output "forgejo_database_secret_arn" {
  description = "Secrets Manager ARN for the dedicated Forgejo application database password."
  value       = aws_secretsmanager_secret.forgejo_database.arn
}

output "database_bootstrap_role_arn" {
  description = "IAM role ARN assumed by the in-cluster database bootstrap job."
  value       = module.database_bootstrap.role_arn
}

output "database_name" {
  description = "Database name used by Forgejo on the staging Aurora cluster."
  value       = "postgres"
}

output "github_actions_role_arn" {
  description = "Set as the AWS_ROLE_ARN variable in the GitHub staging Environment."
  value       = aws_iam_role.github_actions.arn
}

output "external_secrets_role_arn" {
  description = "IAM role assumed by the staging External Secrets Operator service account."
  value       = aws_iam_role.external_secrets.arn
}

output "forgejo_s3_bucket_name" {
  description = "Staging S3 bucket for Forgejo LFS objects."
  value       = module.forgejo_storage.s3_bucket_name
}

output "forgejo_s3_role_arn" {
  description = "Staging IAM role for Forgejo S3 access via IRSA."
  value       = module.forgejo_storage.forgejo_s3_role_arn
}

output "forgejo_efs_file_system_id" {
  description = "Staging EFS filesystem ID for Forgejo repositories."
  value       = module.forgejo_storage.efs_file_system_id
}
