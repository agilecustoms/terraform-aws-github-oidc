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

output "trust_prod_repo_env" {
  description = "Trust policy: jobs of prod_repo in environment prod_env, plus trust_account_root. null w/o prod_repo"
  value       = length(data.aws_iam_policy_document.trust_prod_repo_env) > 0 ? data.aws_iam_policy_document.trust_prod_repo_env[0].json : null
}

output "trust_prod_repo_main" {
  description = "Trust policy: workflows of prod_repo on branch main, plus trust_account_root. null w/o prod_repo"
  value       = one(data.aws_iam_policy_document.trust_prod_repo_main[*].json)
}

output "trust_release_env" {
  description = "Trust policy: jobs in environment release of any repo, plus trust_account_root"
  value       = data.aws_iam_policy_document.trust_release_env.json
}
