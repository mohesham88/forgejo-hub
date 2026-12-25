output "role_arn" {
  description = "IAM role ARN assumed by the Forgejo database bootstrap job."
  value       = aws_iam_role.this.arn
}
