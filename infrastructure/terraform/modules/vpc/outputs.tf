output "vpc_id" {
  value = module.vpc.vpc_id
}

output "private_subnets" {
  value = module.vpc.private_subnets
}

output "private_route_table_ids" {
  description = "Route table IDs associated with the private subnets."
  value       = module.vpc.private_route_table_ids
}

output "public_subnets" {
  value = module.vpc.public_subnets
}