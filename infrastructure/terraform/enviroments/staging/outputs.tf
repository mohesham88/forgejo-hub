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

output "database_endpoint" {
  description = "Aurora PostgreSQL writer endpoint."
  value       = aws_cloudformation_stack.database.outputs["DatabaseEndpoint"]
}

output "database_secret_arn" {
  description = "Aurora-managed master secret ARN."
  value       = aws_cloudformation_stack.database.outputs["DatabaseSecretArn"]
}

output "database_name" {
  description = "Database name used by Forgejo on the staging Aurora cluster."
  value       = "postgres"
}
