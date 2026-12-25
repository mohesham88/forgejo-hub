terraform {
  backend "s3" {
    bucket       = "forgejohub-terraform-state"
    key          = "account-identity/github-oidc.tfstate"
    region       = "eu-north-1"
    encrypt      = true
    use_lockfile = true
  }
}
