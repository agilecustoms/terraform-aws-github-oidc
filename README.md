# terraform-aws-github-oidc

IAM OIDC provider for GitHub Actions and a set of trust policies for CI roles in an AWS account:
any repo of the organization, branch `main`, environment `release`, one repo (branch `main` or environment)

## Usage

```hcl
module "github_oidc" {
  source = "git::https://github.com/agilecustoms/terraform-aws-github-oidc.git?ref=v1.1.0"

  company         = "acme"   # GitHub organization
  github_owner_id = 12345678 # GitHub organization id
  repo_name       = "acme-gitops"
}

resource "aws_iam_role" "deployer" {
  path               = "/ci/"
  name               = "deployer"
  assume_role_policy = module.github_oidc.trust_repo_branch_main
}
```

The IAM OIDC provider is one per account: where another root module already creates it,
set `create_oidc_provider = false`, the module builds its ARN and creates nothing.
Every trust policy also lets people of the account assume the role via SSO roles `sso_roles` (output `trust_account_root`)

### Inputs

| Name                 | Required | Default     | Description                                                                                  |
|----------------------|----------|-------------|----------------------------------------------------------------------------------------------|
| branch               | no       | `null`      | Branch of `repo_name` whose workflows (w/o environment) may assume the role                  |
| company              | yes      |             | GitHub organization name, the owner part of the OIDC sub claim                               |
| create_oidc_provider | no       | `true`      | Create IAM OIDC provider for GitHub Actions, `false`: use the existing one (one per account) |
| environment          | no       | `prod`      | GitHub environment of `repo_name` whose jobs may assume the role                             |
| github_owner_id      | yes      |             | GitHub organization id, GitHub includes it in the OIDC sub claim                             |
| repo_id              | no       | `null`      | GitHub repo id of `repo_name`: the id never changes, the name can. `null` matches any id     |
| repo_name            | no       | `null`      | One repo to trust (ex: a repo with a deploy pipeline), enables outputs `trust_repo*`         |
| sso_roles            | no       | `["Admin"]` | SSO permission sets (role names) that may assume the CI roles of this account                |

### Outputs

| Name                   | Description                                                                                       |
|------------------------|---------------------------------------------------------------------------------------------------|
| oidc_provider_arn      | ARN of IAM OIDC provider for GitHub Actions: created or existing one                              |
| trust_account_root     | People of this account via SSO roles `sso_roles`, no CI                                           |
| trust_company          | Any workflow of any repo of the organization                                                      |
| trust_main_branch      | Workflows on branch `main` (w/o environment) of any repo                                          |
| trust_release_env      | Jobs in environment `release` of any repo                                                         |
| trust_repo             | Any workflow of `repo_name`: any branch, tag, environment or pull request, `null` w/o `repo_name` |
| trust_repo_branch      | Workflows of `repo_name` on branch `branch`, `null` w/o `repo_name` or `branch`                   |
| trust_repo_branch_main | Workflows of `repo_name` on branch `main`, `null` w/o `repo_name`                                 |
| trust_repo_env         | Jobs of `repo_name` in environment `environment`, `null` w/o `repo_name`                          |

## License

Apache 2 Licensed. See [LICENSE](https://github.com/agilecustoms/terraform-aws-github-oidc/blob/main/LICENSE)
