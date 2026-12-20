output "cluster_name" {
  description = "EKS cluster name."
  value       = aws_eks_cluster.this.name
}

output "cluster_security_group_id" {
  description = "EKS cluster security group attached to managed nodes."
  value       = aws_eks_cluster.this.vpc_config[0].cluster_security_group_id
}

output "viewer_role_arn" {
  description = "ARN of the IAM role for read-only access to the EKS cluster."
  value       = aws_iam_role.eks_viewer.arn
}