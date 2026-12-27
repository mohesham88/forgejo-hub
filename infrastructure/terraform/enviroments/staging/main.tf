module "vpc" {
  source = "../../modules/vpc"

  name        = "forgejo-staging"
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

module "forgejo_cloudfront" {
  count  = var.forgejo_origin_domain_name == "" ? 0 : 1
  source = "../../modules/cloudfront"

  name_prefix        = "forgejo-hub"
  environment        = var.environment
  origin_domain_name = var.forgejo_origin_domain_name
}

module "forgejo_storage" {
  source = "../../modules/forgejo-storage"

  name_prefix             = "forgejo-hub"
  environment             = var.environment
  vpc_id                  = module.vpc.vpc_id
  private_route_table_ids = toset(module.vpc.private_route_table_ids)
  efs_subnet_ids = {
    for index, az in var.azs : az => module.vpc.private_subnets[index]
    if az == var.efs_availability_zone
  }
  efs_availability_zone      = var.efs_availability_zone
  eks_node_security_group_id = module.eks.cluster_security_group_id
  oidc_provider_arn          = module.eks.oidc_provider_arn
  oidc_issuer_url            = module.eks.cluster_oidc_issuer_url

  tags = {
    Project     = "Forgejo-Hub"
    Environment = var.environment
  }
}

resource "aws_eks_addon" "efs_csi" {
  cluster_name                = module.eks.cluster_name
  addon_name                  = "aws-efs-csi-driver"
  service_account_role_arn    = module.forgejo_storage.efs_csi_role_arn
  resolve_conflicts_on_create = "OVERWRITE"
  resolve_conflicts_on_update = "PRESERVE"

  depends_on = [
    module.eks,
    module.forgejo_storage,
  ]

  tags = {
    Project     = "Forgejo-Hub"
    Environment = var.environment
  }
}

module "database" {
  source = "../../modules/postgres"

  identifier                 = "forgejo-hub-${var.environment}-postgres-db"
  vpc_id                     = module.vpc.vpc_id
  subnet_ids                 = module.vpc.private_subnets
  allowed_security_group_ids = [module.eks.cluster_security_group_id]
  engine_version             = var.database_engine_version
  instance_class             = var.database_instance_class
  allocated_storage          = var.database_allocated_storage
  max_allocated_storage      = var.database_max_allocated_storage
  multi_az                   = false
  backup_retention_period    = 1
  deletion_protection        = false
  final_snapshot_identifier  = var.database_final_snapshot_identifier

  tags = {
    Project     = "Forgejo-Hub"
    Environment = var.environment
  }
}

resource "aws_secretsmanager_secret" "forgejo_database" {
  name                    = "forgejo-hub-${var.environment}-forgejo-database"
  description             = "Password for the Forgejo application database role."
  recovery_window_in_days = 7

  tags = {
    Project     = "Forgejo-Hub"
    Environment = var.environment
  }
}