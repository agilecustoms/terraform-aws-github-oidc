data "aws_caller_identity" "current" {}

data "aws_partition" "current" {}

locals {
  account_id         = data.aws_caller_identity.current.account_id
  account_arn_prefix = "arn:${data.aws_partition.current.partition}:iam::${local.account_id}"
  oidc_provider      = "token.actions.githubusercontent.com"
  # ARN of an existing provider is built, not looked up: no iam:GetOpenIDConnectProvider permission needed
  oidc_provider_arn = (var.create_oidc_provider ? aws_iam_openid_connect_provider.github[0].arn :
  "${local.account_arn_prefix}:oidc-provider/${local.oidc_provider}")
  # sub claim prefix of repo_name, it always has @{repo id}: null repo_id is '*', any id (sub conditions are StringLike)
  repo_sub = (var.repo_name == null ? null :
  "repo:${var.company}@${var.github_owner_id}/${var.repo_name}@${coalesce(var.repo_id, "*")}")
}

# people of this account: only SSO roles var.sso_roles (ex: via tools assume_role), not apps or other roles
data "aws_iam_policy_document" "trust_account_root" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]
    principals {
      type = "AWS"
      identifiers = [
        "${local.account_arn_prefix}:root",
      ]
    }
    condition {
      test     = "ArnLike"
      variable = "aws:PrincipalArn"
      # path may include the region: aws-reserved/sso.amazonaws.com/{region}/AWSReservedSSO_{permission set}_{id}
      values = [for role in var.sso_roles :
        "${local.account_arn_prefix}:role/aws-reserved/sso.amazonaws.com/*AWSReservedSSO_${role}_*"
      ]
    }
  }
}

# this provider creates a federated principal for github actions to assume
# it is used by all github CI pipelines to assume /ci/{builder|deployer|destroyer} role and provision resources
resource "aws_iam_openid_connect_provider" "github" {
  count = var.create_oidc_provider ? 1 : 0

  url            = "https://${local.oidc_provider}"
  client_id_list = ["sts.amazonaws.com"]
}

# The sub claim of a GitHub Actions token: repo:{org}@{org id}/{repo}@{repo id}:{context}, ex:
# repo:acme@1234567/acme-web@7654321:ref:refs/heads/main
# repo:acme@1234567/acme-web@7654321:ref:refs/heads/feature/login
# repo:acme@1234567/acme-gitops@7654322:environment:dev
# repo:acme@1234567/acme-gitops@7654322:pull_request

# limit to workflows of all repos in the org
# repo:{company}@{id}/*
data "aws_iam_policy_document" "trust_company" {
  source_policy_documents = [
    data.aws_iam_policy_document.trust_account_root.json,
  ]

  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRoleWithWebIdentity"]
    principals {
      type        = "Federated"
      identifiers = [local.oidc_provider_arn]
    }
    condition {
      test     = "StringEquals"
      variable = "${local.oidc_provider}:aud"
      values   = ["sts.amazonaws.com"]
    }
    condition {
      test     = "StringLike"
      variable = "${local.oidc_provider}:sub"
      values   = ["repo:${var.company}@${var.github_owner_id}/*"]
    }
  }
}

# limit to workflows running on 'main' branch
# repo:{company}@{id}/*:ref:refs/heads/main
data "aws_iam_policy_document" "trust_main_branch" {
  source_policy_documents = [
    data.aws_iam_policy_document.trust_account_root.json,
  ]

  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRoleWithWebIdentity"]
    principals {
      type        = "Federated"
      identifiers = [local.oidc_provider_arn]
    }
    condition {
      test     = "StringEquals"
      variable = "${local.oidc_provider}:aud"
      values   = ["sts.amazonaws.com"]
    }
    condition {
      test     = "StringLike"
      variable = "${local.oidc_provider}:sub"
      values   = ["repo:${var.company}@${var.github_owner_id}/*:ref:refs/heads/main"] # only main branch can assume this role
    }
  }
}

# workflow running on any repo in any branch as long as it is in the environment "release"
# usecase: release pipelines (publish software binaries (and more) in artifact storage)
# repo:{company}@{id}/*:environment:release
data "aws_iam_policy_document" "trust_release_env" {
  source_policy_documents = [
    data.aws_iam_policy_document.trust_account_root.json,
  ]

  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRoleWithWebIdentity"]
    principals {
      type        = "Federated"
      identifiers = [local.oidc_provider_arn]
    }
    condition {
      test     = "StringEquals"
      variable = "${local.oidc_provider}:aud"
      values   = ["sts.amazonaws.com"]
    }
    condition {
      test     = "StringLike"
      variable = "${local.oidc_provider}:sub"
      values   = ["repo:${var.company}@${var.github_owner_id}/*:environment:release"] # only environment "release" can assume this role
    }
  }
}

# SPECIFIC REPOS

# limit to workflows of one repo (repo_name): any branch, tag, environment or pull request
# repo:{company}@{id}/{repo-name}@{id?}:*
data "aws_iam_policy_document" "trust_repo" {
  count = var.repo_name != null ? 1 : 0

  source_policy_documents = [
    data.aws_iam_policy_document.trust_account_root.json,
  ]

  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRoleWithWebIdentity"]
    principals {
      type        = "Federated"
      identifiers = [local.oidc_provider_arn]
    }
    condition {
      test     = "StringEquals"
      variable = "${local.oidc_provider}:aud"
      values   = ["sts.amazonaws.com"]
    }
    condition {
      test     = "StringLike"
      variable = "${local.oidc_provider}:sub"
      values   = ["${local.repo_sub}:*"]
    }
  }
}

# limit to jobs of one repo (repo_name) in its environment var.environment
# repo:{company}@{id}/{repo-name}@{id?}:environment:{environment}
data "aws_iam_policy_document" "trust_repo_env" {
  count = var.repo_name != null ? 1 : 0

  source_policy_documents = [
    data.aws_iam_policy_document.trust_account_root.json,
  ]

  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRoleWithWebIdentity"]
    principals {
      type        = "Federated"
      identifiers = [local.oidc_provider_arn]
    }
    condition {
      test     = "StringEquals"
      variable = "${local.oidc_provider}:aud"
      values   = ["sts.amazonaws.com"]
    }
    condition {
      test     = "StringLike"
      variable = "${local.oidc_provider}:sub"
      values   = ["${local.repo_sub}:environment:${var.environment}"]
    }
  }
}

# limit to workflows of one repo on branch var.branch, w/o environment
# repo:{company}@{id}/{repo-name}@{id?}:ref:refs/heads/{branch}
data "aws_iam_policy_document" "trust_repo_branch" {
  count = var.repo_name != null && var.branch != null ? 1 : 0

  source_policy_documents = [
    data.aws_iam_policy_document.trust_account_root.json,
  ]

  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRoleWithWebIdentity"]
    principals {
      type        = "Federated"
      identifiers = [local.oidc_provider_arn]
    }
    condition {
      test     = "StringEquals"
      variable = "${local.oidc_provider}:aud"
      values   = ["sts.amazonaws.com"]
    }
    condition {
      test     = "StringLike"
      variable = "${local.oidc_provider}:sub"
      values   = ["${local.repo_sub}:ref:refs/heads/${var.branch}"]
    }
  }
}

# limit to workflows of one repo on branch 'main', w/o environment
# repo:{company}@{id}/{repo-name}@{id?}:ref:refs/heads/main
data "aws_iam_policy_document" "trust_repo_branch_main" {
  count = var.repo_name != null ? 1 : 0

  source_policy_documents = [
    data.aws_iam_policy_document.trust_account_root.json,
  ]

  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRoleWithWebIdentity"]
    principals {
      type        = "Federated"
      identifiers = [local.oidc_provider_arn]
    }
    condition {
      test     = "StringEquals"
      variable = "${local.oidc_provider}:aud"
      values   = ["sts.amazonaws.com"]
    }
    condition {
      test     = "StringLike"
      variable = "${local.oidc_provider}:sub"
      values   = ["${local.repo_sub}:ref:refs/heads/main"]
    }
  }
}
