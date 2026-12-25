data "aws_caller_identity" "current" {}
data "aws_region" "current" {}

resource "aws_vpc_endpoint" "s3" {
  vpc_id            = var.vpc_id
  service_name      = "com.amazonaws.${data.aws_region.current.region}.s3"
  vpc_endpoint_type = "Gateway"
  route_table_ids   = var.private_route_table_ids

  tags = var.tags
}

resource "aws_s3_bucket" "forgejo" {
  bucket        = "${var.name_prefix}-${data.aws_caller_identity.current.account_id}-${data.aws_region.current.region}-${var.environment}-objects"
  force_destroy = false

  tags = var.tags
}

resource "aws_s3_bucket_public_access_block" "forgejo" {
  bucket = aws_s3_bucket.forgejo.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_ownership_controls" "forgejo" {
  bucket = aws_s3_bucket.forgejo.id

  rule {
    object_ownership = "BucketOwnerEnforced"
  }
}

resource "aws_s3_bucket_versioning" "forgejo" {
  bucket = aws_s3_bucket.forgejo.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_lifecycle_configuration" "forgejo" {
  bucket = aws_s3_bucket.forgejo.id

  depends_on = [aws_s3_bucket_versioning.forgejo]

  rule {
    id     = "expire-old-versions-and-incomplete-uploads"
    status = "Enabled"

    filter {}

    noncurrent_version_expiration {
      noncurrent_days = 90
    }

    abort_incomplete_multipart_upload {
      days_after_initiation = 7
    }
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "forgejo" {
  bucket = aws_s3_bucket.forgejo.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_efs_file_system" "forgejo" {
  creation_token         = "${var.name_prefix}-${var.environment}-repositories"
  encrypted              = true
  performance_mode       = "generalPurpose"
  throughput_mode        = "elastic"
  availability_zone_name = var.efs_availability_zone

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-${var.environment}-repositories"
  })
}

resource "aws_security_group" "efs" {
  name_prefix = "${var.name_prefix}-${var.environment}-efs-"
  description = "Allow NFS from the Forgejo EKS cluster."
  vpc_id      = var.vpc_id

  ingress {
    description     = "NFS from EKS nodes"
    from_port       = 2049
    to_port         = 2049
    protocol        = "tcp"
    security_groups = [var.eks_node_security_group_id]
  }

  tags = var.tags
}

resource "aws_efs_mount_target" "forgejo" {
  for_each = var.efs_subnet_ids

  file_system_id  = aws_efs_file_system.forgejo.id
  subnet_id       = each.value
  security_groups = [aws_security_group.efs.id]
}

resource "aws_efs_backup_policy" "forgejo" {
  file_system_id = aws_efs_file_system.forgejo.id

  backup_policy {
    status = var.enable_automatic_backups ? "ENABLED" : "DISABLED"
  }
}

data "aws_iam_policy_document" "forgejo_assume_role" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [var.oidc_provider_arn]
    }

    condition {
      test     = "StringEquals"
      variable = "${replace(var.oidc_issuer_url, "https://", "")}:aud"
      values   = ["sts.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "${replace(var.oidc_issuer_url, "https://", "")}:sub"
      values   = ["system:serviceaccount:${var.service_account_namespace}:${var.service_account_name}"]
    }
  }
}

resource "aws_iam_role" "forgejo_s3" {
  name               = "${var.name_prefix}-${var.environment}-forgejo-s3"
  assume_role_policy = data.aws_iam_policy_document.forgejo_assume_role.json
  description        = "Allow Forgejo to access its environment-specific S3 object storage bucket."
  tags               = var.tags
}

data "aws_iam_policy_document" "forgejo_s3" {
  statement {
    sid       = "ListForgejoBucket"
    effect    = "Allow"
    actions   = ["s3:ListBucket", "s3:GetBucketLocation", "s3:ListBucketMultipartUploads"]
    resources = [aws_s3_bucket.forgejo.arn]
  }

  statement {
    sid    = "ManageForgejoObjects"
    effect = "Allow"
    actions = [
      "s3:AbortMultipartUpload",
      "s3:DeleteObject",
      "s3:GetObject",
      "s3:ListMultipartUploadParts",
      "s3:PutObject",
    ]
    resources = ["${aws_s3_bucket.forgejo.arn}/lfs/*"]
  }
}

resource "aws_iam_role_policy" "forgejo_s3" {
  name   = "${var.name_prefix}-${var.environment}-forgejo-s3"
  role   = aws_iam_role.forgejo_s3.id
  policy = data.aws_iam_policy_document.forgejo_s3.json
}

data "aws_iam_policy_document" "efs_csi_assume_role" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [var.oidc_provider_arn]
    }

    condition {
      test     = "StringEquals"
      variable = "${replace(var.oidc_issuer_url, "https://", "")}:aud"
      values   = ["sts.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "${replace(var.oidc_issuer_url, "https://", "")}:sub"
      values   = ["system:serviceaccount:kube-system:efs-csi-controller-sa"]
    }
  }
}

resource "aws_iam_role" "efs_csi" {
  name               = "${var.name_prefix}-${var.environment}-efs-csi"
  assume_role_policy = data.aws_iam_policy_document.efs_csi_assume_role.json
  description        = "IAM role for the EKS EFS CSI controller service account."
  tags               = var.tags
}

resource "aws_iam_role_policy_attachment" "efs_csi" {
  role       = aws_iam_role.efs_csi.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonEFSCSIDriverPolicy"
}
