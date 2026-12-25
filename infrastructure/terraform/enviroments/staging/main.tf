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

data "aws_rds_cluster" "database" {
  cluster_identifier = "forgejo-hub-${var.environment}-postgres"
  depends_on         = [aws_cloudformation_stack.database]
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

module "database_bootstrap" {
  source = "../../modules/database-bootstrap"

  name_prefix            = "forgejo-hub"
  environment            = var.environment
  oidc_provider_arn      = module.eks.oidc_provider_arn
  oidc_issuer            = replace(module.eks.cluster_oidc_issuer_url, "https://", "")
  cluster_resource_id    = data.aws_rds_cluster.database.cluster_resource_id
  master_username        = "forgejo"
  application_secret_arn = aws_secretsmanager_secret.forgejo_database.arn

  tags = {
    Project     = "Forgejo-Hub"
    Environment = var.environment
  }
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

resource "aws_security_group" "database" {
  name_prefix = "forgejo-hub-${var.environment}-db-"
  description = "Allow PostgreSQL access from EKS nodes."
  vpc_id      = module.vpc.vpc_id

  ingress {
    description     = "PostgreSQL from the EKS cluster security group"
    from_port       = 5432
    to_port         = 5432
    protocol        = "tcp"
    security_groups = [module.eks.cluster_security_group_id]
  }

  tags = {
    Project     = "Forgejo-Hub"
    Environment = var.environment
  }
}

resource "aws_db_subnet_group" "database" {
  name       = "forgejo-hub-${var.environment}-db"
  subnet_ids = module.vpc.private_subnets

  tags = {
    Project     = "Forgejo-Hub"
    Environment = var.environment
  }
}

resource "aws_cloudformation_stack" "database" {
  name = "forgejo-hub-${var.environment}-aurora"

  template_body = jsonencode({
    AWSTemplateFormatVersion = "2010-09-09"
    Resources = {
      AuroraCluster = {
        Type                = "AWS::RDS::DBCluster"
        DeletionPolicy      = "Delete"
        UpdateReplacePolicy = "Delete"
        Properties = {
          DBClusterIdentifier         = "forgejo-hub-${var.environment}-postgres"
          Engine                      = "aurora-postgresql"
          EngineVersion               = var.database_engine_version
          MasterUsername              = "forgejo"
          ManageMasterUserPassword    = true
          DBSubnetGroupName           = aws_db_subnet_group.database.name
          VpcSecurityGroupIds         = [aws_security_group.database.id]
          EnableVPCNetworking         = true
          EnableInternetAccessGateway = false
          StorageEncrypted            = false
          BackupRetentionPeriod       = 1
          DeletionProtection          = false
          WithExpressConfiguration    = true
          CopyTagsToSnapshot          = true
          Tags = [
            { Key = "Project", Value = "Forgejo-Hub" },
            { Key = "Environment", Value = var.environment }
          ]
        }
      }
    }
    Outputs = {
      DatabaseEndpoint = {
        Value = { "Fn::GetAtt" = ["AuroraCluster", "Endpoint.Address"] }
      }
      DatabaseSecretArn = {
        Value = { "Fn::GetAtt" = ["AuroraCluster", "MasterUserSecret.SecretArn"] }
      }
    }
  })

  tags = {
    Project     = "Forgejo-Hub"
    Environment = var.environment
  }
}