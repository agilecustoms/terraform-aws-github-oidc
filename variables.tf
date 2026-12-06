variable "company" {
  type        = string
  description = "GitHub organization name, the owner part of the OIDC sub claim"
}

variable "create_oidc_provider" {
  type        = bool
  default     = true
  description = "Create IAM OIDC provider for GitHub Actions, false: use the existing one of this account (one per account)"
}

variable "github_owner_id" {
  type        = number
  description = "from Jul 15, 2026 GitHub includes owner_id in the OIDC token, so trust policies need to include owner_id"
}

variable "prod_env" {
  type        = string
  default     = "prod"
  description = "GitHub environment of prod_repo whose jobs may assume the role (output trust_prod_repo_env)"
}

# TODO: rename
variable "prod_repo" {
  type        = string
  default     = null
  description = "Meaning that CI policy will allow assuming role only from this repo in the prod environment"
}

# TODO: rename
variable "prod_repo_id" {
  type        = string
  default     = "*"
  description = "GitHub repo ID for the prod repo"
}

variable "sso_roles" {
  type        = list(string)
  default     = ["Admin"]
  description = "SSO permission sets (role names) that may assume the CI roles of this account"
}
