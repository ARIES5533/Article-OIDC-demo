terraform {
  required_version = ">= 1.10.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  backend "s3" {
    bucket       = "tfstate-oidc-bootstrap-770457184219-us-east-1"
    key          = "accounts/prod/Article-OIDC-demo/terraform.tfstate"
    region       = "us-east-1"
    encrypt      = true
    use_lockfile = true
  }
}

provider "aws" {
  region = "us-east-1"
}

data "aws_iam_policy_document" "deploy_scoped" {
  statement {
    sid       = "DeployTargetExample"
    effect    = "Allow"
    actions   = ["ecs:UpdateService", "ecs:DescribeServices"]
    resources = ["arn:aws:ecs:us-east-1:770457184219:service/prod-cluster/Article-OIDC-demo"]
  }
}

module "github_plan_role" {
  source = "../../modules/github-oidc-role"

  create_oidc_provider = true
  role_name            = "gha-article-oidc-demo-plan"
  allowed_subjects     = ["repo:ARIES5533/Article-OIDC-demo:pull_request"]
  managed_policy_arns  = ["arn:aws:iam::aws:policy/ReadOnlyAccess"]
}

module "github_deploy_role" {
  source = "../../modules/github-oidc-role"

  create_oidc_provider = false
  role_name            = "gha-article-oidc-demo-prod-deploy"
  allowed_subjects     = ["repo:ARIES5533@102994775/Article-OIDC-demo@1508522064:environment:production"]
  inline_policy_json   = data.aws_iam_policy_document.deploy_scoped.json
}


output "plan_role_arn" {
  value = module.github_plan_role.role_arn
}

output "deploy_role_arn" {
  value = module.github_deploy_role.role_arn
}
