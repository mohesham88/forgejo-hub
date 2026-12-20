module "vpc" {
  source = "../../modules/vpc"

  name        = "forgejo-prod"
  environment = var.environment

  cidr = var.cidr

  azs             = var.azs
  public_subnets  = var.public_subnets
  private_subnets = var.private_subnets
}

module "eks" {
  source = "../../modules/eks"

  name               = "forgejo-hub"
  environment        = var.environment
  kubernetes_version = var.kubernetes_version

  private_subnet_ids           = module.vpc.private_subnets
  endpoint_public_access_cidrs = var.endpoint_public_access_cidrs

  node_instance_types = var.node_instances_type

  node_desired_size = var.node_desired_size
  node_min_size     = var.node_min_size
  node_max_size     = var.node_max_size

  tags = {
    Project     = "Forgejo-Hub"
    Environment = var.environment
  }
}

module "database" {
  source = "../../modules/aurora"

  cluster_identifier         = "forgejo-hub-${var.environment}-postgres"
  vpc_id                     = module.vpc.vpc_id
  subnet_ids                 = module.vpc.private_subnets
  availability_zones         = var.azs
  allowed_security_group_ids = [module.eks.cluster_security_group_id]
  engine_version             = var.database_engine_version

  min_capacity              = var.database_min_capacity
  max_capacity              = var.database_max_capacity
  seconds_until_auto_pause  = null
  instance_count            = 2
  backup_retention_period   = 7
  deletion_protection       = true
  skip_final_snapshot       = false
  final_snapshot_identifier = var.database_final_snapshot_identifier

  tags = {
    Project     = "Forgejo-Hub"
    Environment = var.environment
  }
}