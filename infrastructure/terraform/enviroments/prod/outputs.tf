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

output "eks_viewer_role_arn" {
  description = "Assume this IAM role to access the production EKS cluster with view-only permissions."
  value       = module.eks.viewer_role_arn
}