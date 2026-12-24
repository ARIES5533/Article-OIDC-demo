terraform {
  required_version = ">= 1.10.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  backend "s3" {
    bucket       = "tfstate-oidc-staging-595083028195-us-east-1-aries"
    key          = "accounts/staging/Article-OIDC-demo/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
  }
}

provider "aws" {
  region = "us-east-1"
}

module "github_staging_deploy_role" {
  source = "../../modules/github-oidc-role"

  create_oidc_provider = true
  role_name            = "gha-article-oidc-demo-staging-deploy"
  allowed_subjects = [
    "repo:ARIES5533@102994775/Article-OIDC-demo@1508522064:environment:staging",
  ]
  tags = {
    Project     = "Article-OIDC-demo"
    Environment = "staging"
    ManagedBy   = "terraform"
  }
}

output "staging_deploy_role_arn" {
  value = module.github_staging_deploy_role.role_arn
}
