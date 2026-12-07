output "oidc_provider_arn" {
  description = "ARN of IAM OIDC provider for GitHub Actions: created or existing one (create_oidc_provider = false)"
  value       = local.oidc_provider_arn
}

output "trust_account_root" {
  description = "Trust policy: people of this account via SSO roles sso_roles, no CI"
  value       = data.aws_iam_policy_document.trust_account_root.json
}

output "trust_company" {
  description = "Trust policy: any workflow of any repo of the organization, plus trust_account_root"
  value       = data.aws_iam_policy_document.trust_company.json
}

output "trust_main_branch" {
  description = "Trust policy: workflows on branch main (w/o environment) of any repo, plus trust_account_root"
  value       = data.aws_iam_policy_document.trust_main_branch.json
}

output "trust_release_env" {
  description = "Trust policy: jobs in environment release of any repo, plus trust_account_root"
  value       = data.aws_iam_policy_document.trust_release_env.json
}

output "trust_repo" {
  description = "Trust policy: any workflow of repo_name, plus trust_account_root"
  value       = one(data.aws_iam_policy_document.trust_repo[*].json)
}

output "trust_repo_branch" {
  description = "Trust policy: workflows of repo_name on branch var.branch, plus trust_account_root. null w/o branch"
  value       = one(data.aws_iam_policy_document.trust_repo_branch[*].json)
}

output "trust_repo_branch_main" {
  description = "Trust policy: workflows of repo_name on branch main, plus trust_account_root"
  value       = one(data.aws_iam_policy_document.trust_repo_branch_main[*].json)
}

output "trust_repo_env" {
  description = "Trust policy: jobs of repo_name in environment var.environment, plus trust_account_root"
  value       = one(data.aws_iam_policy_document.trust_repo_env[*].json)
}
