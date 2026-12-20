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