provider "aws" {
  region = var.aws_region
}

resource "aws_iam_openid_connect_provider" "github_actions" {
  url            = "https://token.actions.githubusercontent.com"
  client_id_list = ["sts.amazonaws.com"]

  tags = {
    Project   = "Forgejo-Hub"
    ManagedBy = "Terraform"
    Purpose   = "GitHub Actions federation"
  }
}
