# Changelog

## [3.0.6](https://github.com/agilecustoms/terraform-aws-github-oidc/compare/v3.0.5...v3.0.6) (2026-12-26)

### Miscellaneous

* release@v7 instead of the beta channel ([e5918b2](https://github.com/agilecustoms/terraform-aws-github-oidc/commit/e5918b242eb734512c6db9a672c06bdfede5bf5d))


## [3.0.5](https://github.com/agilecustoms/terraform-aws-github-oidc/compare/v3.0.4...v3.0.5) (2026-12-21)

### Build System

* lefthook.yml maps changed files to lint and test targets ([8a0b9f1](https://github.com/agilecustoms/terraform-aws-github-oidc/commit/8a0b9f18af827a25671f26e8b22d7ed21b915ff2))
* lint target renamed to lint-tf [skip ci] ([a634741](https://github.com/agilecustoms/terraform-aws-github-oidc/commit/a634741d127807bceb39775d2449752c1a1903b9))


## [3.0.4](https://github.com/agilecustoms/terraform-aws-github-oidc/compare/v3.0.3...v3.0.4) (2026-12-19)

### Miscellaneous

* release@beta to test release v7 ([46b6873](https://github.com/agilecustoms/terraform-aws-github-oidc/commit/46b6873c6eb60b2499fa670fc47e9c6d866944e1))


## [3.0.3](https://github.com/agilecustoms/terraform-aws-github-oidc/compare/v3.0.2...v3.0.3) (2026-12-19)

### Build System

* floating-tags false in .release.yml instead of the workflow input ([e99b60d](https://github.com/agilecustoms/terraform-aws-github-oidc/commit/e99b60d4e598f3ff8daaebbe306977c3219eb6ca))


## [3.0.2](https://github.com/agilecustoms/terraform-aws-github-oidc/compare/v3.0.1...v3.0.2) (2026-12-19)

### Build System

* release@v6 instead of the beta channel ([e3d1238](https://github.com/agilecustoms/terraform-aws-github-oidc/commit/e3d1238b0f6df3f38f896e955e8930a81ec8c007))


## [3.0.1](https://github.com/agilecustoms/terraform-aws-github-oidc/compare/v3.0.0...v3.0.1) (2026-12-18)

### Build System

* .release.yml replaces .releaserc.json, release@beta ([197fd43](https://github.com/agilecustoms/terraform-aws-github-oidc/commit/197fd43e3577d0672ef731fd358a72f92f631fa6))


## [3.0.0](https://github.com/agilecustoms/terraform-aws-github-oidc/compare/v2.1.1...v3.0.0) (2026-12-17)

### ⚠ BREAKING CHANGES

* AWS provider >= 6.0, README for the Terraform Registry

### Features

* AWS provider >= 6.0, README for the Terraform Registry ([df82ceb](https://github.com/agilecustoms/terraform-aws-github-oidc/commit/df82cebc3e2a074b350e8f4fde274529a706ca7a))


## [2.1.1](https://github.com/agilecustoms/terraform-aws-github-oidc/compare/v2.1.0...v2.1.1) (2026-12-16)

### Dependencies update

* release with GitHub App instead of PAT GH_PUBLIC_RELEASES_TOKEN ([f32244f](https://github.com/agilecustoms/terraform-aws-github-oidc/commit/f32244f0ef3cf5f50ff519aa7df9f9715fa626ba))


## [2.1.0](https://github.com/agilecustoms/terraform-aws-github-oidc/compare/v2.0.0...v2.1.0) (2026-12-07)

### Features

* output trust_repo: any workflow of repo_name ([c60fa7b](https://github.com/agilecustoms/terraform-aws-github-oidc/commit/c60fa7b65d90fb29d2b440864973ae733f501087))


## [2.0.0](https://github.com/agilecustoms/terraform-aws-github-oidc/compare/v1.1.0...v2.0.0) (2026-12-06)

### ⚠ BREAKING CHANGES

* repo_id is a number, null (default) matches any id
* generic inputs and outputs, not tied to prod

### Features

* generic inputs and outputs, not tied to prod ([84870df](https://github.com/agilecustoms/terraform-aws-github-oidc/commit/84870df8c9b328f01161a6d92894cb3abf40ea7b))
* repo_id is a number, null (default) matches any id ([0bf1458](https://github.com/agilecustoms/terraform-aws-github-oidc/commit/0bf145852cf0922e920448b918e94388993597d8))


## [1.1.0](https://github.com/agilecustoms/terraform-aws-github-oidc/compare/v1.0.0...v1.1.0) (2026-12-06)

### Features

* create_oidc_provider = false uses the existing OIDC provider of the account, output oidc_provider_arn ([6fd3b0f](https://github.com/agilecustoms/terraform-aws-github-oidc/commit/6fd3b0f3a3b3565c30bbd28463394768a3f5f041))


# Changelog

## 1.0.0 (2026-12-06)

### Features

* module github_ci moved from infrastructure-core ([73d929d](https://github.com/agilecustoms/terraform-aws-github-oidc/commit/73d929d5d8b0b235f48ade4904fffc34440e66e4))