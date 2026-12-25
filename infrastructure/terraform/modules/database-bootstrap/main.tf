data "aws_caller_identity" "current" {}
data "aws_partition" "current" {}
data "aws_region" "current" {}

data "aws_iam_policy_document" "assume_role" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [var.oidc_provider_arn]
    }

    condition {
      test     = "StringEquals"
      variable = "${var.oidc_issuer}:aud"
      values   = ["sts.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "${var.oidc_issuer}:sub"
      values   = ["system:serviceaccount:forgejo:forgejo-db-bootstrap"]
    }
  }
}

resource "aws_iam_role" "this" {
  name               = "${var.name_prefix}-${var.environment}-db-bootstrap"
  description        = "Allows the Forgejo database bootstrap job to connect to Aurora using IAM authentication."
  assume_role_policy = data.aws_iam_policy_document.assume_role.json

  tags = var.tags
}

data "aws_iam_policy_document" "permissions" {
  statement {
    sid       = "ConnectAsAuroraMaster"
    effect    = "Allow"
    actions   = ["rds-db:connect"]
    resources = ["arn:${data.aws_partition.current.partition}:rds-db:${data.aws_region.current.region}:${data.aws_caller_identity.current.account_id}:dbuser:${var.cluster_resource_id}/${var.master_username}"]
  }

  statement {
    sid       = "ReadForgejoDatabasePassword"
    effect    = "Allow"
    actions   = ["secretsmanager:GetSecretValue"]
    resources = [var.application_secret_arn]
  }
}

resource "aws_iam_role_policy" "this" {
  name   = "${var.name_prefix}-${var.environment}-db-bootstrap"
  role   = aws_iam_role.this.id
  policy = data.aws_iam_policy_document.permissions.json
}
