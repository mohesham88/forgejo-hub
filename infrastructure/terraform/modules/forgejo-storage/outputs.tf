output "s3_bucket_name" {
  description = "Environment-specific private S3 bucket for Forgejo object storage."
  value       = aws_s3_bucket.forgejo.bucket
}

output "s3_bucket_arn" {
  value = aws_s3_bucket.forgejo.arn
}

output "forgejo_s3_role_arn" {
  description = "IAM role ARN to annotate on Forgejo's Kubernetes service account."
  value       = aws_iam_role.forgejo_s3.arn
}

output "efs_file_system_id" {
  description = "EFS filesystem ID for the Forgejo repository storage class."
  value       = aws_efs_file_system.forgejo.id
}

output "efs_availability_zone" {
  description = "EFS availability zone; null for Regional EFS."
  value       = aws_efs_file_system.forgejo.availability_zone_name
}

output "efs_csi_role_arn" {
  description = "IAM role assumed by the EKS EFS CSI controller service account."
  value       = aws_iam_role.efs_csi.arn
}
