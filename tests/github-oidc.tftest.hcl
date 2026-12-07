# No AWS credentials needed: aws_iam_policy_document is evaluated locally, caller identity and OIDC provider are
# overridden (never sent to AWS). Apply, not plan: policy documents depend on the provider, so they are read on apply

provider "aws" {
  region                      = "us-east-1"
  access_key                  = "mock"
  secret_key                  = "mock"
  skip_credentials_validation = true
  skip_requesting_account_id  = true
  skip_metadata_api_check     = true
}

override_data {
  target = data.aws_caller_identity.current
  values = {
    account_id = "123456789012"
  }
}

override_resource {
  target = aws_iam_openid_connect_provider.github
  values = {
    arn = "arn:aws:iam::123456789012:oidc-provider/token.actions.githubusercontent.com"
  }
}

variables {
  company         = "acme"
  github_owner_id = 1234567
}

run "defaults" {
  command = apply

  assert {
    condition     = aws_iam_openid_connect_provider.github[0].url == "https://token.actions.githubusercontent.com"
    error_message = "OIDC provider must be GitHub Actions"
  }

  assert {
    condition = anytrue([for s in jsondecode(output.trust_company).Statement :
      try(s.Condition.StringLike["token.actions.githubusercontent.com:sub"], null) == "repo:acme@1234567/*"
    ])
    error_message = "trust_company must trust any repo of the owner, with owner id"
  }

  assert {
    condition = anytrue([for s in jsondecode(output.trust_main_branch).Statement :
      try(s.Condition.StringLike["token.actions.githubusercontent.com:sub"], null) == "repo:acme@1234567/*:ref:refs/heads/main"
    ])
    error_message = "trust_main_branch must trust only branch main"
  }

  assert {
    condition = anytrue([for s in jsondecode(output.trust_release_env).Statement :
      try(s.Condition.StringLike["token.actions.githubusercontent.com:sub"], null) == "repo:acme@1234567/*:environment:release"
    ])
    error_message = "trust_release_env must trust only environment release"
  }

  assert {
    condition = alltrue([for s in jsondecode(output.trust_account_root).Statement :
      s.Action == "sts:AssumeRole"
      && s.Condition.ArnLike["aws:PrincipalArn"] == "arn:aws:iam::123456789012:role/aws-reserved/sso.amazonaws.com/*AWSReservedSSO_Admin_*"
    ])
    error_message = "trust_account_root must trust only SSO role Admin of this account"
  }

  assert {
    condition = alltrue([
      for o in [
        output.trust_repo, output.trust_repo_branch, output.trust_repo_branch_main, output.trust_repo_env
      ] : o == null
    ])
    error_message = "repo trust policies must be null w/o repo_name"
  }
}

run "repo_name" {
  command = apply

  variables {
    repo_name = "acme-gitops"
    repo_id   = 7654321
  }

  assert {
    condition = anytrue([for s in jsondecode(output.trust_repo).Statement :
      try(s.Condition.StringLike["token.actions.githubusercontent.com:sub"], null) == "repo:acme@1234567/acme-gitops@7654321:*"
    ])
    error_message = "trust_repo must trust any workflow of repo_name only"
  }

  assert {
    condition = anytrue([for s in jsondecode(output.trust_repo_env).Statement :
      try(s.Condition.StringLike["token.actions.githubusercontent.com:sub"], null) == "repo:acme@1234567/acme-gitops@7654321:environment:prod"
    ])
    error_message = "trust_repo_env must trust only repo_name in environment var.environment (default prod)"
  }

  assert {
    condition = anytrue([for s in jsondecode(output.trust_repo_branch_main).Statement :
      try(s.Condition.StringLike["token.actions.githubusercontent.com:sub"], null) == "repo:acme@1234567/acme-gitops@7654321:ref:refs/heads/main"
    ])
    error_message = "trust_repo_branch_main must trust only repo_name on branch main"
  }

  assert {
    condition     = output.trust_repo_branch == null
    error_message = "trust_repo_branch must be null w/o branch"
  }
}

run "existing_oidc_provider" {
  command = apply

  variables {
    create_oidc_provider = false
  }

  assert {
    condition     = length(aws_iam_openid_connect_provider.github) == 0
    error_message = "OIDC provider must not be created when create_oidc_provider = false"
  }

  assert {
    condition     = output.oidc_provider_arn == "arn:aws:iam::123456789012:oidc-provider/token.actions.githubusercontent.com"
    error_message = "ARN of the existing OIDC provider must be built from partition and account id"
  }

  assert {
    condition = anytrue([for s in jsondecode(output.trust_company).Statement :
      try(s.Principal.Federated, null) == output.oidc_provider_arn
    ])
    error_message = "trust_company must trust the existing OIDC provider"
  }
}

run "repo_branch" {
  command = apply

  variables {
    repo_name = "acme-app"
    branch    = "release/*"
  }

  assert {
    condition = anytrue([for s in jsondecode(output.trust_repo_branch).Statement :
      try(s.Condition.StringLike["token.actions.githubusercontent.com:sub"], null) == "repo:acme@1234567/acme-app@*:ref:refs/heads/release/*"
    ])
    error_message = "trust_repo_branch must trust only repo_name on branch var.branch, any repo id by default"
  }
}
