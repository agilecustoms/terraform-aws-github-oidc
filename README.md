# terraform-aws-github-oidc

IAM OIDC provider for GitHub Actions and a set of trust policies for CI roles in an AWS account:
any repo of the organization, branch `main`, environment `release`, one prod repo (branch `main` or environment)

## Usage

```hcl
module "github_oidc" {
  source = "git::https://github.com/agilecustoms/terraform-aws-github-oidc.git?ref=v1.1.0"

  company         = "acme"   # GitHub organization
  github_owner_id = 12345678 # GitHub organization id
  prod_repo       = "acme-gitops"
}

resource "aws_iam_role" "deployer" {
  path               = "/ci/"
  name               = "deployer"
  assume_role_policy = module.github_oidc.trust_prod_repo_main
}
```

The IAM OIDC provider is one per account: where another root module already creates it,
set `create_oidc_provider = false`, the module builds its ARN and creates nothing.
Every trust policy also lets people of the account assume the role via SSO roles `sso_roles` (output `trust_account_root`)

### Inputs

| Name                 | Required | Default     | Description                                                                                  |
|----------------------|----------|-------------|----------------------------------------------------------------------------------------------|
| company              | yes      |             | GitHub organization name, the owner part of the OIDC sub claim                               |
| create_oidc_provider | no       | `true`      | Create IAM OIDC provider for GitHub Actions, `false`: use the existing one (one per account) |
| github_owner_id      | yes      |             | GitHub organization id, GitHub includes it in the OIDC sub claim                             |
| prod_env             | no       | `prod`      | GitHub environment of `prod_repo` whose jobs may assume the role                             |
| prod_repo            | no       | `null`      | Repo with the prod deploy pipeline, enables outputs `trust_prod_repo_*`                      |
| prod_repo_id         | no       | `*`         | GitHub repo id of `prod_repo`                                                                |
| sso_roles            | no       | `["Admin"]` | SSO permission sets (role names) that may assume the CI roles of this account                |

### Outputs

| Name                 | Description                                                                     |
|----------------------|---------------------------------------------------------------------------------|
| oidc_provider_arn    | ARN of IAM OIDC provider for GitHub Actions: created or existing one            |
| trust_account_root   | People of this account via SSO roles `sso_roles`, no CI                         |
| trust_company        | Any workflow of any repo of the organization                                    |
| trust_main_branch    | Workflows on branch `main` (w/o environment) of any repo                        |
| trust_prod_repo_env  | Jobs of `prod_repo` in environment `prod_env`, `null` w/o `prod_repo`           |
| trust_prod_repo_main | Workflows of `prod_repo` on branch `main`, `null` w/o `prod_repo`               |
| trust_release_env    | Jobs in environment `release` of any repo                                       |

## License

Apache 2 Licensed. See [LICENSE](https://github.com/agilecustoms/terraform-aws-github-oidc/blob/main/LICENSE)
