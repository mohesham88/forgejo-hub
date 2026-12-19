output "cluster_name" {
  description = "EKS cluster name."
  value       = aws_eks_cluster.this.name
}

output "viewer_role_arn" {
  description = "ARN of the IAM role for read-only access to the EKS cluster."
  value       = aws_iam_role.eks_viewer.arn
}