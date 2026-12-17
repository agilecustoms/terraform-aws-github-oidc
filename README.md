[![Terraform Registry][terraform-registry-badge]][terraform-registry]
[![License][license-badge]][license]

# terraform-aws-github-oidc

IAM OIDC provider for GitHub Actions and a set of trust policies for CI roles in an AWS account:
any repo of the organization, branch `main`, environment `release`, one repo (any workflow, a branch, an environment).
Attach a trust policy to a role, give the role the permissions of one CI step
(ex: [terraform-aws-ci-builder][ci-builder], [terraform-aws-ci-publisher][ci-publisher]),
and workflows assume it with `aws-actions/configure-aws-credentials`: no long-lived AWS keys in GitHub secrets

## Highlights

- Trust policies ready to use, from the whole organization down to one branch or environment of one repo
- Matches the organization id and (optionally) the repo id, so a renamed or recreated repo can't inherit the trust
- Every policy also lets people of the account assume the role via chosen SSO roles, to debug CI locally
- `create_oidc_provider = false` reuses the OIDC provider of the account (IAM allows one per issuer)

## Usage

```hcl
module "github_oidc" {
  source = "agilecustoms/github-oidc/aws"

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
Every trust policy also lets people of the account assume the role via SSO roles `sso_roles`
(output `trust_account_root`)

### How it works

A GitHub Actions job gets an OIDC token whose `sub` claim says where it runs:
`repo:{org}@{org id}/{repo}@{repo id}:{context}`, where context is `ref:refs/heads/{branch}`, `ref:refs/tags/{tag}`,
`environment:{name}` or `pull_request`. Each trust policy allows `sts:AssumeRoleWithWebIdentity` for a pattern
of this claim (and audience `sts.amazonaws.com`), ex: `repo:acme@12345678/acme-gitops@*:ref:refs/heads/main`.
Ids: the organization id is required (`github_owner_id`), the repo id is optional (`repo_id`, `*` w/o it).
Find them with `gh api orgs/acme --jq .id` and `gh api repos/acme/acme-gitops --jq .id`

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

## Requirements

| Name      | Version  |
|-----------|----------|
| terraform | >= 1.5.7 |
| aws       | >= 6.0   |

## Providers

| Name | Version |
|------|---------|
| aws  | >= 6.0  |

## Modules

No modules.

## Resources

| Name                                                    | Type     |
|---------------------------------------------------------|----------|
| [aws_iam_openid_connect_provider.github][oidc-provider] | resource |

## Authors

Module is maintained by [Alexey Chekulaev][alexey-chekulaev]

## License

Apache 2 Licensed. See [LICENSE][license] for full details

## Copyright

Copyright 2025 [Alexey Chekulaev][alexey-chekulaev]

[alexey-chekulaev]: https://github.com/laxa1986
[ci-builder]: https://github.com/agilecustoms/terraform-aws-ci-builder
[ci-publisher]: https://github.com/agilecustoms/terraform-aws-ci-publisher
[license]: https://github.com/agilecustoms/terraform-aws-github-oidc/blob/main/LICENSE
[license-badge]: https://img.shields.io/github/license/agilecustoms/terraform-aws-github-oidc
[oidc-provider]: https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_openid_connect_provider
[terraform-registry]: https://registry.terraform.io/modules/agilecustoms/github-oidc/aws/latest
[terraform-registry-badge]: https://img.shields.io/badge/Terraform-Module-blue.svg
