output "aws_region" {
  description = "AWS region where the platform is deployed."
  value       = var.aws_region
}

output "cluster_name" {
  description = "EKS cluster name."
  value       = module.eks.cluster_name
}

output "cluster_endpoint" {
  description = "EKS API endpoint. Kubernetes access is still IAM-authenticated."
  value       = module.eks.cluster_endpoint
}

output "github_actions_role_arn" {
  description = "IAM role ARN to set as the GitHub Actions repository variable AWS_ROLE_ARN."
  value       = aws_iam_role.github_actions.arn
}

output "database_secret_arn" {
  description = "Aurora-managed master secret ARN to set as FORGEJO_DATABASE_SECRET_ARN."
  value       = module.database.master_user_secret_arn
}

output "database_endpoint" {
  description = "Aurora PostgreSQL writer endpoint."
  value       = module.database.endpoint
}

output "database_reader_endpoint" {
  description = "Aurora PostgreSQL reader endpoint."
  value       = module.database.reader_endpoint
}

output "object_storage_bucket" {
  description = "Private, versioned S3 bucket reserved for Forgejo object storage integration."
  value       = aws_s3_bucket.forgejo.bucket
}
