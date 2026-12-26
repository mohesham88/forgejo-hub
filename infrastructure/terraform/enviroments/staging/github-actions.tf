data "aws_iam_policy_document" "github_actions_assume_role" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [var.github_oidc_provider_arn]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:aud"
      values   = ["sts.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "token.actions.githubusercontent.com:sub"
      values   = [var.github_actions_oidc_subject]
    }
  }
}

resource "aws_iam_role" "github_actions" {
  name               = "forgejo-hub-staging-github-deploy"
  description        = "GitHub Actions deployment role for the Forgejo staging EKS cluster."
  assume_role_policy = data.aws_iam_policy_document.github_actions_assume_role.json

  tags = {
    Project     = "Forgejo-Hub"
    Environment = "staging"
  }
}

data "aws_iam_policy_document" "github_actions_permissions" {
  statement {
    sid       = "DescribeStagingCluster"
    effect    = "Allow"
    actions   = ["eks:DescribeCluster"]
    resources = [module.eks.cluster_arn]
  }
  statement {
    sid       = "InitializeForgejoDatabasePassword"
    effect    = "Allow"
    actions   = ["secretsmanager:ListSecretVersionIds", "secretsmanager:PutSecretValue"]
    resources = [aws_secretsmanager_secret.forgejo_database.arn]
  }
}

resource "aws_iam_role_policy" "github_actions" {
  name   = "forgejo-hub-staging-github-deploy"
  role   = aws_iam_role.github_actions.id
  policy = data.aws_iam_policy_document.github_actions_permissions.json
}

data "aws_iam_policy_document" "external_secrets_assume_role" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [module.eks.oidc_provider_arn]
    }

    condition {
      test     = "StringEquals"
      variable = "${replace(module.eks.cluster_oidc_issuer_url, "https://", "")}:aud"
      values   = ["sts.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "${replace(module.eks.cluster_oidc_issuer_url, "https://", "")}:sub"
      values   = ["system:serviceaccount:external-secrets:external-secrets"]
    }
  }
}

resource "aws_iam_role" "external_secrets" {
  name               = "forgejo-hub-staging-external-secrets"
  description        = "Allows the staging External Secrets Operator to read the Forgejo database secret."
  assume_role_policy = data.aws_iam_policy_document.external_secrets_assume_role.json

  tags = {
    Project     = "Forgejo-Hub"
    Environment = "staging"
  }
}

data "aws_iam_policy_document" "external_secrets_permissions" {
  statement {
    sid     = "ReadStagingDatabaseSecret"
    effect  = "Allow"
    actions = ["secretsmanager:DescribeSecret", "secretsmanager:GetSecretValue"]
    resources = [
      module.database.master_user_secret_arn,
      aws_secretsmanager_secret.forgejo_database.arn,
    ]
  }
}

resource "aws_iam_role_policy" "external_secrets" {
  name   = "forgejo-hub-staging-external-secrets"
  role   = aws_iam_role.external_secrets.id
  policy = data.aws_iam_policy_document.external_secrets_permissions.json
}

resource "aws_eks_access_entry" "github_actions" {
  cluster_name  = module.eks.cluster_name
  principal_arn = aws_iam_role.github_actions.arn
  type          = "STANDARD"
}

resource "aws_eks_access_policy_association" "github_actions" {
  cluster_name  = module.eks.cluster_name
  principal_arn = aws_eks_access_entry.github_actions.principal_arn
  policy_arn    = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy"

  access_scope {
    type = "cluster"
  }
}
