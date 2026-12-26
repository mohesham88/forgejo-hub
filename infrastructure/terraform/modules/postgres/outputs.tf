output "identifier" {
  description = "RDS PostgreSQL DB instance identifier."
  value       = aws_db_instance.database.identifier
}

output "endpoint" {
  description = "RDS PostgreSQL endpoint hostname."
  value       = aws_db_instance.database.address
}

output "master_user_secret_arn" {
  description = "RDS-managed Secrets Manager secret containing the administrative DB password."
  value       = aws_db_instance.database.master_user_secret[0].secret_arn
}

output "security_group_id" {
  description = "Security group attached to the RDS DB instance."
  value       = aws_security_group.database.id
}
