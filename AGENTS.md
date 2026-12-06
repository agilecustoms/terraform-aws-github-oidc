# AGENTS.md

`README.md` is its public page (GitHub, Terraform Registry): only user-facing content goes there, internals are here

## Tech summary

- Language: Terraform
- Artifact: Terraform module, version = git tag `v{version}`, w/o floating tags (`floating-tags: false`),
  released by CI with *release* on push to `main`. Private repo for now, Terraform Registry once public

## Context

*infrastructure-core* uses it in every AWS account that has CI roles (`aws/account_dist`, `aws/project_*/account_*`)

## Change together

- README Inputs table must match `variables.tf` (names, required, defaults), Outputs table must match `outputs.tf`

## Development

`make lint test-tf-validate test-tf`, all targets are in [Makefile](Makefile).
`test-tf` runs `terraform test` (`tests/github-oidc.tftest.hcl`) with `command = apply`: caller identity and
OIDC provider are overridden (never sent to AWS), policy documents are local, so no AWS credentials are needed

## Release procedure

There is no prerelease channel: `Validate` (lint, `terraform test`) runs before `Release`,
then every push to `main` is released. Users pin a version (no floating tags)
