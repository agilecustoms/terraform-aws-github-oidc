data "aws_caller_identity" "current" {}

locals {
  account_id    = data.aws_caller_identity.current.account_id
  oidc_provider = "token.actions.githubusercontent.com"
}

# people of this account: only SSO roles var.sso_roles (ex: via tools assume_role), not apps or other roles
data "aws_iam_policy_document" "trust_account_root" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]
    principals {
      type = "AWS"
      identifiers = [
        "arn:aws:iam::${local.account_id}:root",
      ]
    }
    condition {
      test     = "ArnLike"
      variable = "aws:PrincipalArn"
      # path may include the region: aws-reserved/sso.amazonaws.com/{region}/AWSReservedSSO_{permission set}_{id}
      values = [for role in var.sso_roles :
        "arn:aws:iam::${local.account_id}:role/aws-reserved/sso.amazonaws.com/*AWSReservedSSO_${role}_*"
      ]
    }
  }
}

# this provider creates a federated principal for github actions to assume
# it is used by all github CI pipelines to assume /ci/{builder|deployer|destroyer} role and provision resources
resource "aws_iam_openid_connect_provider" "github" {
  url            = "https://${local.oidc_provider}"
  client_id_list = ["sts.amazonaws.com"]
}

# :sub variable can take the following values:
# repo:agilecustoms/tt-web:ref:refs/heads/main
# repo:agilecustoms/tt-web:ref:refs/heads/feature/login
# repo:agilecustoms/tt-gitops:environment:dev
# repo:agilecustoms/tt-gitops:environment:prod
data "aws_iam_policy_document" "trust_company" {
  source_policy_documents = [
    data.aws_iam_policy_document.trust_account_root.json,
  ]

  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRoleWithWebIdentity"]
    principals {
      type        = "Federated"
      identifiers = [aws_iam_openid_connect_provider.github.arn]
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

# limit to workflows running on 'main' branch AND not using environment!
# repo:agilecustoms/tt-web:ref:refs/heads/main
data "aws_iam_policy_document" "trust_main_branch" {
  source_policy_documents = [
    data.aws_iam_policy_document.trust_account_root.json,
  ]

  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRoleWithWebIdentity"]
    principals {
      type        = "Federated"
      identifiers = [aws_iam_openid_connect_provider.github.arn]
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

# limit to workflows of one repo that has a deploy pipeline (such as *-gitops) in its environment prod_env
# (StringLike: prod_repo_id defaults to '*'), repo:agilecustoms@org_id/tt-gitops@repo_id:environment:prod
data "aws_iam_policy_document" "trust_prod_repo_env" {
  count = var.prod_repo != null ? 1 : 0

  source_policy_documents = [
    data.aws_iam_policy_document.trust_account_root.json,
  ]

  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRoleWithWebIdentity"]
    principals {
      type        = "Federated"
      identifiers = [aws_iam_openid_connect_provider.github.arn]
    }
    condition {
      test     = "StringEquals"
      variable = "${local.oidc_provider}:aud"
      values   = ["sts.amazonaws.com"]
    }
    condition {
      test     = "StringLike"
      variable = "${local.oidc_provider}:sub"
      values   = ["${local.prod_repo}:environment:${var.prod_env}"]
    }
  }
}

# limit to workflows of one repo on branch 'main', w/o environment (StringLike: prod_repo_id defaults to '*')
# repo:agilecustoms@org_id/env-gitops@repo_id:ref:refs/heads/main
locals {
  prod_repo = (var.prod_repo == null ? null :
  "repo:${var.company}@${var.github_owner_id}/${var.prod_repo}@${var.prod_repo_id}")
}

data "aws_iam_policy_document" "trust_prod_repo_main" {
  count = var.prod_repo != null ? 1 : 0

  source_policy_documents = [
    data.aws_iam_policy_document.trust_account_root.json,
  ]

  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRoleWithWebIdentity"]
    principals {
      type        = "Federated"
      identifiers = [aws_iam_openid_connect_provider.github.arn]
    }
    condition {
      test     = "StringEquals"
      variable = "${local.oidc_provider}:aud"
      values   = ["sts.amazonaws.com"]
    }
    condition {
      test     = "StringLike"
      variable = "${local.oidc_provider}:sub"
      values   = ["${local.prod_repo}:ref:refs/heads/main"]
    }
  }
}

# repo:agilecustoms@org_id/tt-web@repo_id:environment:release
data "aws_iam_policy_document" "trust_release_env" {
  source_policy_documents = [
    data.aws_iam_policy_document.trust_account_root.json,
  ]

  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRoleWithWebIdentity"]
    principals {
      type        = "Federated"
      identifiers = [aws_iam_openid_connect_provider.github.arn]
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
