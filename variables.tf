variable "branch" {
  type        = string
  default     = null
  description = "Branch of repo_name whose workflows (w/o environment) may assume the role (output trust_repo_branch)"
}

variable "company" {
  type        = string
  description = "GitHub organization name, the owner part of the OIDC sub claim"
}

variable "create_oidc_provider" {
  type        = bool
  default     = true
  description = "Create IAM OIDC provider for GitHub Actions, false: use the existing one (one per account)"
}

variable "environment" {
  type        = string
  default     = "prod"
  description = "GitHub environment of repo_name whose jobs may assume the role (output trust_repo_env)"
}

variable "github_owner_id" {
  type        = number
  description = "from Jul 15, 2026 GitHub includes owner_id in the OIDC token, so trust policies need to include owner_id"
}

variable "repo_id" {
  type        = string
  default     = "*"
  description = "GitHub repo id of repo_name: the id never changes, the name can. Default '*' matches any id"
}

variable "repo_name" {
  type        = string
  default     = null
  description = "One repo to trust (ex: a repo with a deploy pipeline), enables outputs trust_repo_* (null w/o it)"
}

variable "sso_roles" {
  type        = list(string)
  default     = ["Admin"]
  description = "SSO permission sets (role names) that may assume the CI roles of this account"
}
