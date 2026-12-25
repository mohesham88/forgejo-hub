output "cluster_identifier" {
  description = "Aurora cluster identifier."
  value       = aws_rds_cluster.database.cluster_identifier
}

output "cluster_resource_id" {
  description = "Immutable Aurora cluster resource ID used in IAM database authentication policies."
  value       = aws_rds_cluster.database.cluster_resource_id
}

output "endpoint" {
  description = "Aurora writer endpoint."
  value       = aws_rds_cluster.database.endpoint
}

output "reader_endpoint" {
  description = "Aurora reader endpoint."
  value       = aws_rds_cluster.database.reader_endpoint
}

output "master_user_secret_arn" {
  description = "Secrets Manager ARN for the Aurora-managed master credentials."
  value       = aws_rds_cluster.database.master_user_secret[0].secret_arn
}

output "security_group_id" {
  description = "Security group attached to the Aurora cluster."
  value       = aws_security_group.database.id
}
